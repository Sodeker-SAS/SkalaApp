import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/core/network/network_status.dart';
import 'package:skala/domian/entities/remision.dart';
import 'package:skala/domian/repositories/detalles_remision/detalles_remision_general_repository.dart';

/// Fix: precarga detalles al listar obra; solo GET si falta en SQLite + throttle.
class PrecargarDetallesRemisionesUseCase {
  PrecargarDetallesRemisionesUseCase(
    this._detalleGeneral,
    this._network, {
    AppLogger? logger,
    Duration delayEntrePeticiones = const Duration(seconds: 2),
  }) : _logger = logger ?? AppLogger.instance,
       _delayEntrePeticiones = delayEntrePeticiones;

  final DetalleRemisionGeneralRepository _detalleGeneral;
  final NetworkStatus _network;
  final AppLogger _logger;
  final Duration _delayEntrePeticiones;

  /// [generation] / [isCancelled]: el controller puede abortar al salir o recargar.
  Future<void> call(
    List<Remision> remisiones, {
    int generation = 0,
    bool Function()? isCancelled,
  }) async {
    if (remisiones.isEmpty) return;
    if (!await _network.isOnline) {
      _logger.info(
        'Precarga detalle omitida: sin red',
        tag: 'PrecargaDetalle',
      );
      return;
    }

    var descargados = 0;
    var omitidosLocal = 0;

    for (final remision in remisiones) {
      if (isCancelled?.call() ?? false) {
        _logger.info(
          'Precarga detalle cancelada (gen=$generation)',
          tag: 'PrecargaDetalle',
        );
        return;
      }

      final codigo = remision.codigoRemision.trim();
      if (codigo.isEmpty) continue;

      // Fix: si ya está en SQLite, cero impacto en la API.
      if (await _detalleGeneral.tieneDetalleLocal(consecutivo: codigo)) {
        omitidosLocal++;
        continue;
      }

      await Future<void>.delayed(_delayEntrePeticiones);
      if (isCancelled?.call() ?? false) return;

      try {
        await _detalleGeneral.fetchDetalleRemisionGeneral(consecutivo: codigo);
        descargados++;
      } on AppException catch (e, st) {
        _logger.warning(
          'Precarga detalle omitida $codigo: $e',
          tag: 'PrecargaDetalle',
        );
        _logger.error(
          'Precarga detalle',
          error: e,
          stackTrace: st,
          tag: 'PrecargaDetalle',
        );
        // Fix: ante 429 abortar el resto; no seguir golpeando el API.
        if (_esRateLimit(e)) {
          _logger.warning(
            'Precarga detenida por rate limit; reintentar al volver a entrar',
            tag: 'PrecargaDetalle',
          );
          break;
        }
      }
    }

    _logger.info(
      'Precarga detalle fin: descargados=$descargados '
      'yaLocal=$omitidosLocal total=${remisiones.length}',
      tag: 'PrecargaDetalle',
    );
  }

  bool _esRateLimit(AppException e) {
    final text = e.message.toLowerCase();
    return text.contains('429') || text.contains('rate');
  }
}
