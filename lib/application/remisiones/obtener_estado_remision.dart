import 'package:skala/application/remisiones/buscar_remision_por_codigo.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/core/text/display_text_normalizer.dart';
import 'package:skala/domain/repositories/remision_repository.dart';

/// Fix: estado actual de la remisión para el detalle (GENERAL). El encabezado
/// GET /remision/{codigo} no trae estado; se lee del listado de remisiones de
/// la obra (que sí lo trae). Sin obra (flujo del conductor) se ubica la obra
/// igual que al abrir desde una notificación. null = no se pudo leer.
class ObtenerEstadoRemisionUseCase {
  ObtenerEstadoRemisionUseCase(
    this._remisiones,
    this._buscarPorCodigo, {
    AppLogger? logger,
  }) : _logger = logger ?? AppLogger.instance;

  static const _tag = 'EstadoRemision';
  final RemisionRepository _remisiones;
  final BuscarRemisionPorCodigoUseCase _buscarPorCodigo;
  final AppLogger _logger;

  Future<int?> call({
    required String codigoRemision,
    required String consecutivoObra,
  }) async {
    final code = normalizeDisplayText(codigoRemision);
    if (code.isEmpty) return null;
    final obraCode = consecutivoObra.trim();
    if (obraCode.isEmpty) {
      final found = await _buscarPorCodigo(code);
      return found?.remision.estadoRemision;
    }
    try {
      final remisiones = await _remisiones.fetchRemisiones(
        consecutivoObra: obraCode,
      );
      for (final remision in remisiones) {
        if (remision.codigoRemision == code) return remision.estadoRemision;
      }
      _logger.warning('Remisión $code no está en la obra $obraCode', tag: _tag);
    } on AppException catch (e) {
      _logger.warning('Estado de la remisión $code no leído: $e', tag: _tag);
    }
    return null;
  }
}
