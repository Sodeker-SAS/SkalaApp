import 'package:skala/application/seguimiento/cargar_adjuntos_seguimiento.dart';
import 'package:skala/application/seguimiento/cargar_seguimientos_obra.dart';
import 'package:skala/application/seguimiento/cargar_seguimientos_remision.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domain/entities/seguimiento/seguimiento_adjunto.dart';
import 'package:skala/domain/entities/seguimiento/seguimiento_obra.dart';

class SeguimientoRemotoFeed {
  SeguimientoRemotoFeed({
    required CargarSeguimientosObraUseCase cargarPorObra,
    required CargarSeguimientosRemisionUseCase cargarPorRemision,
    required CargarAdjuntosSeguimientoUseCase cargarAdjuntos,
  }) : _cargarPorObra = cargarPorObra,
       _cargarPorRemision = cargarPorRemision,
       _cargarAdjuntos = cargarAdjuntos;

  final CargarSeguimientosObraUseCase _cargarPorObra;
  final CargarSeguimientosRemisionUseCase _cargarPorRemision;
  final CargarAdjuntosSeguimientoUseCase _cargarAdjuntos;
  final Map<int, Future<List<SeguimientoAdjunto>>> _adjuntosPorSeguimiento = {};

  Future<List<SeguimientoObra>> load({
    required String projectCode,
    required String remisionCode,
  }) async {
    try {
      final items = remisionCode.isNotEmpty
          ? await _cargarPorRemision(remisionCode)
          : await _cargarPorObra(projectCode);
      _adjuntosPorSeguimiento.clear();
      return items;
    } on AppException catch (e, st) {
      AppLogger.instance.error(
        remisionCode.isNotEmpty
            ? 'Error cargando seguimientos de la remisión $remisionCode'
            : 'Error cargando seguimientos de la obra $projectCode',
        error: e,
        stackTrace: st,
        tag: 'Seguimiento',
      );
      return const [];
    }
  }

  Future<List<SeguimientoAdjunto>> cargarAdjuntos(int trackingCode) {
    return _adjuntosPorSeguimiento.putIfAbsent(
      trackingCode,
      () => _cargarAdjuntos(trackingCode).catchError((Object e, StackTrace st) {
        _adjuntosPorSeguimiento.remove(trackingCode);
        AppLogger.instance.error(
          'Error cargando adjuntos del seguimiento $trackingCode',
          error: e,
          stackTrace: st,
          tag: 'Seguimiento',
        );
        return const <SeguimientoAdjunto>[];
      }),
    );
  }
}
