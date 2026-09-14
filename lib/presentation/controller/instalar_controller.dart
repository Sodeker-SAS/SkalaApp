import 'package:flutter/foundation.dart';
import 'package:skala/application/instalacion/cargar_instalacion.dart';
import 'package:skala/application/instalacion/guardar_instalacion.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/error/error_mapper.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domain/services/pasos_instalacion_reglas.dart';
import 'package:skala/domain/services/porcentaje_instalacion_reglas.dart';

// Refactor: estado de pantalla; reglas de porcentaje en domian y persistencia vía use cases.
class InstalarController extends ChangeNotifier {
  InstalarController(
    this._cargarInstalacion,
    this._guardarInstalacion, {
    required String obra,
    double porcentajeInicial = 0,
  }) : _obra = obra,
       porcentaje = PorcentajeInstalacionReglas.normalizar(porcentajeInicial) {
    // Fix: % del listado marca cantidad de pasos; sin flujo, los índices son independientes.
    pasosCompletados = PasosInstalacionReglas.indicesDesdeCantidad(
      _cantidadDesdePorcentaje(porcentaje),
    );
    _fechasPasos = List<DateTime?>.filled(
      PasosInstalacionReglas.totalPasos,
      null,
    );
  }

  final CargarInstalacionUseCase _cargarInstalacion;
  final GuardarInstalacionUseCase _guardarInstalacion;
  final String _obra;

  double porcentaje;
  // Fix: Set de índices (no contador secuencial) para registrar pasos en cualquier orden.
  Set<int> pasosCompletados = {};
  List<DateTime?> _fechasPasos = const [];

  bool busy = false;
  bool cargandoInicial = false;
  String? errorMessage;

  String get obra => _obra;

  DateTime? fechaRegistroPaso(int indicePaso) {
    if (indicePaso < 0 || indicePaso >= _fechasPasos.length) return null;
    return _fechasPasos[indicePaso];
  }

  Future<void> cargarProgreso() async {
    cargandoInicial = true;
    errorMessage = null;
    notifyListeners();

    try {
      // Fix: si no hay preferencia, se conserva el % inicial de la estructura (listado).
      final guardado = await _cargarInstalacion(_obra);
      if (guardado != null) {
        porcentaje = PorcentajeInstalacionReglas.normalizar(
          guardado.porcentaje,
        );
        _aplicarFechasGuardadas(guardado.fechasPasos);
      }
      // Fix: fechas guardadas mandan; si no hay, se infiere por % (legacy).
      final desdeFechas = PasosInstalacionReglas.indicesDesdeFechas(
        _fechasPasos,
      );
      pasosCompletados = desdeFechas.isNotEmpty
          ? desdeFechas
          : PasosInstalacionReglas.indicesDesdeCantidad(
              _cantidadDesdePorcentaje(porcentaje),
            );
    } on AppException catch (e, st) {
      AppLogger.instance.error(
        'Error cargando progreso de instalación',
        error: e,
        stackTrace: st,
        tag: 'Instalar',
      );
      errorMessage = ErrorMapper.toUserMessage(e);
    } catch (e, st) {
      AppLogger.instance.error(
        'Error inesperado cargando instalación',
        error: e,
        stackTrace: st,
        tag: 'Instalar',
      );
      errorMessage = ErrorMapper.fromObject(e);
    } finally {
      cargandoInicial = false;
      notifyListeners();
    }
  }

  bool puedeRegistrarPaso(int indicePaso) =>
      PasosInstalacionReglas.puedeRegistrar(
        pasosCompletados: pasosCompletados,
        indicePaso: indicePaso,
      );

  bool pasoCompletado(int indicePaso) => PasosInstalacionReglas.estaCompletado(
    pasosCompletados: pasosCompletados,
    indicePaso: indicePaso,
  );

  static int _cantidadDesdePorcentaje(double porcentaje) {
    final entero = PorcentajeInstalacionReglas.porcentajeEntero(porcentaje);
    return (entero / PasosInstalacionReglas.incrementoEntero).round().clamp(
      0,
      PasosInstalacionReglas.totalPasos,
    );
  }

  void _aplicarFechasGuardadas(List<DateTime?> guardadas) {
    _fechasPasos = List<DateTime?>.filled(
      PasosInstalacionReglas.totalPasos,
      null,
    );
    for (var i = 0; i < guardadas.length && i < _fechasPasos.length; i++) {
      _fechasPasos[i] = guardadas[i];
    }
  }

  void aumentarPorcentaje() {
    porcentaje = PorcentajeInstalacionReglas.aumentar(porcentaje);
    notifyListeners();
  }

  void disminuirPorcentaje() {
    porcentaje = PorcentajeInstalacionReglas.disminuir(porcentaje);
    notifyListeners();
  }

  bool get puedeAumentar =>
      PorcentajeInstalacionReglas.puedeAumentar(porcentaje);

  bool get puedeDisminuir =>
      PorcentajeInstalacionReglas.puedeDisminuir(porcentaje);

  Future<bool> guardarInstalacion() async {
    busy = true;
    errorMessage = null;
    notifyListeners();

    try {
      await _guardarInstalacion(
        obra: _obra,
        porcentaje: porcentaje,
        fechasPasos: _fechasPasos,
      );
      return true;
    } on AppException catch (e, st) {
      AppLogger.instance.error(
        'Error guardando instalación',
        error: e,
        stackTrace: st,
        tag: 'Instalar',
      );
      errorMessage = ErrorMapper.toUserMessage(e);
      return false;
    } catch (e, st) {
      AppLogger.instance.error(
        'Error inesperado guardando instalación',
        error: e,
        stackTrace: st,
        tag: 'Instalar',
      );
      errorMessage = ErrorMapper.fromObject(e);
      return false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<bool> _persistirPorcentaje() async {
    try {
      await _guardarInstalacion(
        obra: _obra,
        porcentaje: porcentaje,
        fechasPasos: _fechasPasos,
      );
      return true;
    } on AppException catch (e, st) {
      AppLogger.instance.error(
        'Error persistiendo paso de instalación',
        error: e,
        stackTrace: st,
        tag: 'Instalar',
      );
      errorMessage = ErrorMapper.toUserMessage(e);
      notifyListeners();
      return false;
    } catch (e, st) {
      AppLogger.instance.error(
        'Error inesperado persistiendo paso',
        error: e,
        stackTrace: st,
        tag: 'Instalar',
      );
      errorMessage = ErrorMapper.fromObject(e);
      notifyListeners();
      return false;
    }
  }

  Future<void> registrarPaso(int indicePaso) async {
    if (!puedeRegistrarPaso(indicePaso)) return;
    // Fix: guardar momento del registro para mostrarlo bajo el título del paso.
    _fechasPasos[indicePaso] = DateTime.now();
    // Fix: marca solo ese índice; ya no avanza un contador secuencial.
    pasosCompletados = PasosInstalacionReglas.registrarPaso(
      pasosCompletados: pasosCompletados,
      indicePaso: indicePaso,
    );
    porcentaje = PasosInstalacionReglas.porcentajeDesdePasos(pasosCompletados);
    notifyListeners();
    await _persistirPorcentaje();
  }
}
