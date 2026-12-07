import 'package:skala/core/config/retention_config.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domain/repositories/instalacion_repository.dart';
import 'package:skala/domain/repositories/pending_sync_repository.dart';

/// Fix: libera SharedPreferences de instalaciones ya cerradas. Solo borra si
/// está al 100% (cerrada, no va a recibir más pasos), el API ya confirmó el
/// envío (syncedAt) y no quedó ninguna encolada sin poder enviarse — nunca
/// borra una instalación en curso, sin confirmar o pendiente.
class PurgarInstalacionesCompletadasUseCase {
  PurgarInstalacionesCompletadasUseCase(
    this._instalacion,
    this._pending, {
    this.retencion = purgeRetention,
    AppLogger? logger,
  }) : _logger = logger ?? AppLogger.instance;

  final InstalacionRepository _instalacion;
  final PendingSyncRepository _pending;
  final Duration retencion;
  final AppLogger _logger;

  Future<int> call() async {
    final obras = await _instalacion.listarObrasGuardadas();
    if (obras.isEmpty) return 0;

    final pendientesIds = (await _pending.listPending())
        .map((e) => e.id)
        .toSet();

    final ahora = DateTime.now();
    var eliminadas = 0;

    for (final obra in obras) {
      final instalacion = await _instalacion.leerInstalacion(obra);
      if (instalacion == null) continue;

      // Fix: instalación en curso (<100%); todavía puede recibir pasos.
      if (instalacion.porcentaje < 1) continue;

      final syncedAt = instalacion.syncedAt;
      // Fix: nunca confirmado por el API; no hay nada que dé por "cerrado".
      if (syncedAt == null) continue;

      // Fix: sigue en la cola de reintento; no borrar hasta que se envíe.
      if (pendientesIds.contains('porcentaje_$obra')) continue;

      if (ahora.difference(syncedAt) < retencion) continue;

      await _instalacion.eliminar(obra);
      eliminadas++;
    }

    if (eliminadas > 0) {
      _logger.info(
        'Purgadas $eliminadas instalaciones completadas '
        '(>${retencion.inDays}d desde sincronizado)',
        tag: 'PurgeInstalacion',
      );
    }
    return eliminadas;
  }
}
