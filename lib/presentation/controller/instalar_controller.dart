import 'package:flutter/foundation.dart';
import 'package:skala/application/instalacion/cargar_instalacion.dart';
import 'package:skala/application/instalacion/guardar_instalacion.dart';
import 'package:skala/application/instalacion/guardar_instalacion_local.dart';
import 'package:skala/application/instalacion/progreso_instalacion.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/error/error_mapper.dart';
import 'package:skala/core/logging/app_logger.dart';

class InstalarController extends ChangeNotifier {
  InstalarController(
    this._cargarInstalacion,
    this._guardarInstalacion,
    this._guardarInstalacionLocal,
    this._installationProgress, {
    required String obra,
    double porcentajeInicial = 0,
    String? productionOrder,
    int? piece,
    List<String> remoteStepCodes = const [],
    int? installationStatus,
  }) : _obra = obra,
       _installationStatus = installationStatus,
       _porcentajeRemoto = porcentajeInicial,
       _productionOrder = productionOrder,
       _piece = piece,
       porcentaje = _installationProgress.normalizar(porcentajeInicial) {
    // Fix: % del listado marca cantidad de pasos; sin flujo, los índices son independientes.
    // Fix: proceso_instalacion del API manda sobre el % (40% ≠ siempre los 2
    // primeros pasos); son pasos ya subidos.
    _remoteSteps = _installationProgress.pasosDesdeCodigos(remoteStepCodes);
    pasosCompletados = _remoteSteps.isNotEmpty
        ? {..._remoteSteps}
        : _installationProgress.pasosDesdePorcentaje(porcentaje);
    // Fix: lo que viene del % del backend ya está guardado (no se revierte).
    _pasosGuardados = {...pasosCompletados};
    _fechasPasos = List<DateTime?>.filled(
      _installationProgress.totalPasos,
      null,
    );
  }

  final CargarInstalacionUseCase _cargarInstalacion;
  final GuardarInstalacionUseCase _guardarInstalacion;
  // Fix: "Registrar" paso solo guarda en local; "Guardar" envía al backend.
  final GuardarInstalacionLocalUseCase _guardarInstalacionLocal;
  // Refactor: reglas de pasos/% vía use case (antes domain/services directo).
  final ProgresoInstalacionUseCase _installationProgress;
  // Fix: clave local (OP-P{pieza}); OP + pieza van al endpoint por pieza.
  final String _obra;
  final String? _productionOrder;
  final int? _piece;
  // Fix: estado_instalacion del API; 2 = instalada → GUARDAR bloqueado.
  final int? _installationStatus;
  // Fix: % del API al abrir; con estado 1 y 100 % (dato viejo) también cierra.
  final double _porcentajeRemoto;

  double porcentaje;
  // Fix: Set de índices (no contador secuencial) para registrar pasos en cualquier orden.
  Set<int> pasosCompletados = {};
  List<DateTime?> _fechasPasos = const [];
  // Fix: pasos enviados con "Guardar instalación"; ya no se pueden revertir.
  Set<int> _pasosGuardados = {};
  // Fix: pasos de proceso_instalacion (backend); cuentan como guardados.
  Set<int> _remoteSteps = {};

  bool busy = false;
  bool cargandoInicial = false;
  String? errorMessage;

  String get obra => _obra;

  bool get instalacionCerrada =>
      _installationProgress.instalacionCerrada(
        _installationStatus,
        percentage: _porcentajeRemoto,
      );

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
      // Fix: los pasos guardados siguen completados aunque no tengan fecha.
      pasosCompletados = {
        ..._installationProgress.pasosIniciales(
          stepDates: _fechasPasos,
          percentage: porcentaje,
          remoteSteps: _remoteSteps,
        ),
        ...?guardado?.pasosGuardados,
      };
      _pasosGuardados = {
        ..._installationProgress.pasosGuardadosIniciales(
          completedSteps: pasosCompletados,
          stepDates: _fechasPasos,
          storedSavedSteps: guardado != null
              ? guardado.pasosGuardados
              : const <int>{},
        ),
        ..._remoteSteps,
      };
      // Fix: con pasos del API el % sale de los pasos (local puede estar viejo).
      if (_remoteSteps.isNotEmpty) {
        porcentaje = _installationProgress.porcentajeDesdePasos(
          pasosCompletados,
        );
      }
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

  bool puedeRevertirPaso(int indicePaso) => _installationProgress.puedeRevertir(
    completedSteps: pasosCompletados,
    savedSteps: _pasosGuardados,
    stepIndex: indicePaso,
  );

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
    if (instalacionCerrada) return false;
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
      await _guardarInstalacionLocal(
        obra: _obra,
        porcentaje: porcentaje,
        fechasPasos: _fechasPasos,
        pasosGuardados: _pasosGuardados,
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

  // Fix: revierte un paso registrado y no guardado; solo en local, igual que
  // registrar ("Guardar instalación" envía el % final).
  Future<void> revertirPaso(int indicePaso) async {
    if (!puedeRevertirPaso(indicePaso)) return;
    _fechasPasos[indicePaso] = null;
    pasosCompletados = _installationProgress.revertirPaso(
      completedSteps: pasosCompletados,
      stepIndex: indicePaso,
    );
    porcentaje = _installationProgress.porcentajeDesdePasos(pasosCompletados);
    notifyListeners();
    await _persistirPorcentaje();
  }
}
