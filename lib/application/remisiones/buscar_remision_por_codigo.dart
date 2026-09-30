import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/core/text/display_text_normalizer.dart';
import 'package:skala/domain/entities/obra.dart';
import 'package:skala/domain/entities/remision.dart';
import 'package:skala/domain/repositories/detalles_remision/detalles_remision_general_repository.dart';
import 'package:skala/domain/repositories/obra_repository.dart';
import 'package:skala/domain/repositories/remision_repository.dart';

class RemisionWithObra {
  const RemisionWithObra({required this.remision, required this.obra});

  final Remision remision;
  final Obra obra;
}

/// Fix: la notificación solo trae el código de la remisión y el API no tiene
/// búsqueda por código. Se ubica la obra por la dirección del encabezado y se
/// confirma que su listado contenga la remisión (así se obtienen obra y fecha
/// reales, igual que al entrar desde el listado).
class BuscarRemisionPorCodigoUseCase {
  BuscarRemisionPorCodigoUseCase({
    required DetalleRemisionGeneralRepository detalle,
    required ObraRepository obras,
    required RemisionRepository remisiones,
    AppLogger? logger,
  }) : _detalle = detalle,
       _obras = obras,
       _remisiones = remisiones,
       _logger = logger ?? AppLogger.instance;

  static const _tag = 'BuscarRemision';
  final DetalleRemisionGeneralRepository _detalle;
  final ObraRepository _obras;
  final RemisionRepository _remisiones;
  final AppLogger _logger;

  /// Devuelve null si no se pudo ubicar (sin red y sin cache, o sin coincidencia).
  Future<RemisionWithObra?> call(String remisionCode) async {
    final code = normalizeDisplayText(remisionCode);
    if (code.isEmpty) return null;
    try {
      final general = await _detalle.fetchDetalleRemisionGeneral(
        consecutivo: code,
      );
      final candidates = await _obras.findCachedByAddress(
        address: general.direccion,
        city: general.ciudad,
      );
      for (final obra in candidates) {
        final match = await _findInObra(obra, code);
        if (match != null) {
          return RemisionWithObra(remision: match, obra: obra);
        }
      }
      _logger.warning(
        'Remisión $code sin obra ubicada (${candidates.length} candidatas)',
        tag: _tag,
      );
    } on AppException catch (e) {
      _logger.warning('No se pudo buscar la remisión $code: $e', tag: _tag);
    }
    return null;
  }

  // Fix: si una candidata falla (sin cache), se sigue con la siguiente.
  Future<Remision?> _findInObra(Obra obra, String code) async {
    final obraCode = obra.referencia.trim();
    if (obraCode.isEmpty) return null;
    try {
      final remisiones = await _remisiones.fetchRemisiones(
        consecutivoObra: obraCode,
      );
      for (final remision in remisiones) {
        if (remision.codigoRemision == code) return remision;
      }
    } on AppException catch (e) {
      _logger.warning(
        'Remisiones de obra $obraCode no disponibles: $e',
        tag: _tag,
      );
    }
    return null;
  }
}
