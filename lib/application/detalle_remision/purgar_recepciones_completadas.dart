import 'package:skala/core/config/retention_config.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domain/repositories/pending_sync_repository.dart';
import 'package:skala/domain/repositories/recepcion_remision_repository.dart';

class PurgarRecepcionesCompletadasUseCase {
  PurgarRecepcionesCompletadasUseCase(
    this._recepcion,
    this._pending, {
    this.retencion = purgeRetention,
    AppLogger? logger,
  }) : _logger = logger ?? AppLogger.instance;

  final RecepcionRemisionRepository _recepcion;
  final PendingSyncRepository _pending;
  final Duration retencion;
  final AppLogger _logger;

  Future<int> call() async {
    final codigos = await _recepcion.listarRemisionesGuardadas();
    if (codigos.isEmpty) return 0;

    final pendientesIds = (await _pending.listPending())
        .map((e) => e.id)
        .toSet();

    final ahora = DateTime.now();
    var eliminadas = 0;

    for (final codigo in codigos) {
      final registrada = await _recepcion.leerRegistrada(codigo);
      if (registrada == null) continue;

      final syncedAt = registrada.syncedAt;
      // Fix: nunca confirmada por el API; no hay nada que dé por "cerrada".
      if (syncedAt == null) continue;
      // Fix: sigue en la cola de reintento; no borrar hasta que se envíe.
      if (pendientesIds.contains('recepcion_$codigo')) continue;
      if (ahora.difference(syncedAt) < retencion) continue;

      await _recepcion.eliminar(codigo);
      eliminadas++;
    }

    if (eliminadas > 0) {
      _logger.info(
        'Purgadas $eliminadas recepciones completadas '
        '(>${retencion.inDays}d desde sincronizado)',
        tag: 'PurgeRecepcion',
      );
    }
    return eliminadas;
  }
}
