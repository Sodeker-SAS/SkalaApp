import 'package:flutter/foundation.dart';
import 'package:skala/aplication/instalacion/cargar_instalacion.dart';
import 'package:skala/aplication/instalacion/guardar_instalacion.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/error/error_mapper.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domian/services/porcentaje_instalacion_reglas.dart';

// Refactor: estado de pantalla; reglas de porcentaje en domian y persistencia vía use cases.
class InstalarController extends ChangeNotifier {
  InstalarController(
    this._cargarInstalacion,
    this._guardarInstalacion, {
    required String obra,
    double porcentajeInicial = 0,
  }) : _obra = obra,
       porcentaje = PorcentajeInstalacionReglas.normalizar(porcentajeInicial);

  final CargarInstalacionUseCase _cargarInstalacion;
  final GuardarInstalacionUseCase _guardarInstalacion;
  final String _obra;

  double porcentaje;
  bool busy = false;
  bool cargandoInicial = false;
  String? errorMessage;

  String get obra => _obra;

  Future<void> cargarProgreso() async {
    cargandoInicial = true;
    errorMessage = null;
    notifyListeners();

    try {
      // Fix: si no hay preferencia, se conserva el % inicial de la estructura (listado).
      final guardado = await _cargarInstalacion(_obra);
      if (guardado != null) {
        porcentaje = PorcentajeInstalacionReglas.normalizar(guardado);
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

  void aumentarPorcentaje() {
    porcentaje = PorcentajeInstalacionReglas.aumentar(porcentaje);
    notifyListeners();
  }

  void disminuirPorcentaje() {
    porcentaje = PorcentajeInstalacionReglas.disminuir(porcentaje);
    notifyListeners();
  }

  bool get puedeAumentar => PorcentajeInstalacionReglas.puedeAumentar(porcentaje);

  bool get puedeDisminuir => PorcentajeInstalacionReglas.puedeDisminuir(porcentaje);

  Future<bool> guardarInstalacion() async {
    busy = true;
    errorMessage = null;
    notifyListeners();

    try {
      await _guardarInstalacion(obra: _obra, porcentaje: porcentaje);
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
}
