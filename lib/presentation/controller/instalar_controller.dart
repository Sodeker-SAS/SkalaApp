import 'package:flutter/foundation.dart';
import 'package:skala/application/instalacion/cargar_instalacion.dart';
import 'package:skala/application/instalacion/guardar_instalacion.dart';
import 'package:skala/application/instalacion/progreso_instalacion.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/error/error_mapper.dart';
import 'package:skala/core/logging/app_logger.dart';

class InstalarController extends ChangeNotifier {
  InstalarController(
    this._cargarInstalacion,
    this._guardarInstalacion,
    this._installationProgress, {
    required String obra,
    double porcentajeInicial = 0,
    String? productionOrder,
    int? piece,
  }) : _obra = obra,
       _productionOrder = productionOrder,
       _piece = piece,
       porcentaje = _installationProgress.normalizar(porcentajeInicial) {
    // Fix: % del listado marca cantidad de pasos; sin flujo, los índices son independientes.
    pasosCompletados = _installationProgress.pasosDesdePorcentaje(porcentaje);
    _fechasPasos = List<DateTime?>.filled(
      _installationProgress.totalPasos,
      null,
    );
  }

  final CargarInstalacionUseCase _cargarInstalacion;
  final GuardarInstalacionUseCase _guardarInstalacion;
  // Refactor: reglas de pasos/% vía use case (antes domain/services directo).
  final ProgresoInstalacionUseCase _installationProgress;
  // Fix: clave local (OP-P{pieza}); OP + pieza van al endpoint por pieza.
  final String _obra;
  final String? _productionOrder;
  final int? _piece;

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
        porcentaje = _installationProgress.normalizar(guardado.porcentaje);
        _aplicarFechasGuardadas(guardado.fechasPasos);
      }
      pasosCompletados = _installationProgress.pasosIniciales(
        stepDates: _fechasPasos,
        percentage: porcentaje,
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

  bool puedeRegistrarPaso(int indicePaso) => _installationProgress
      .puedeRegistrar(completedSteps: pasosCompletados, stepIndex: indicePaso);

  bool pasoCompletado(int indicePaso) => _installationProgress.estaCompletado(
    completedSteps: pasosCompletados,
    stepIndex: indicePaso,
  );

  void _aplicarFechasGuardadas(List<DateTime?> guardadas) {
    _fechasPasos = List<DateTime?>.filled(
      _installationProgress.totalPasos,
      null,
    );
    for (var i = 0; i < guardadas.length && i < _fechasPasos.length; i++) {
      _fechasPasos[i] = guardadas[i];
    }
  }

  Future<bool> guardarInstalacion() async {
    busy = true;
    errorMessage = null;
    notifyListeners();

    try {
      await _guardarInstalacion(
        obra: _obra,
        porcentaje: porcentaje,
        fechasPasos: _fechasPasos,
        productionOrder: _productionOrder,
        piece: _piece,
        completedSteps: pasosCompletados,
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
        productionOrder: _productionOrder,
        piece: _piece,
        completedSteps: pasosCompletados,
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
    pasosCompletados = _installationProgress.registrarPaso(
      completedSteps: pasosCompletados,
      stepIndex: indicePaso,
    );
    porcentaje = _installationProgress.porcentajeDesdePasos(pasosCompletados);
    notifyListeners();
    await _persistirPorcentaje();
  }
}
