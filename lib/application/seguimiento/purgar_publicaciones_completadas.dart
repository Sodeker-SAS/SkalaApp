import 'package:skala/core/config/retention_config.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domain/repositories/pending_sync_repository.dart';
import 'package:skala/domain/repositories/seguimiento_repository.dart';

class PurgarPublicacionesCompletadasUseCase {
  PurgarPublicacionesCompletadasUseCase(
    this._seguimiento,
    this._pending, {
    this.retencion = purgeRetention,
    AppLogger? logger,
  }) : _logger = logger ?? AppLogger.instance;

  final SeguimientoRepository _seguimiento;
  final PendingSyncRepository _pending;
  final Duration retencion;
  final AppLogger _logger;

  Future<int> call() async {
    final publicaciones = await _seguimiento.listarGuardadas();
    if (publicaciones.isEmpty) return 0;

    final pendientesIds = (await _pending.listPending())
        .map((e) => e.id)
        .toSet();

    final ahora = DateTime.now();
    var eliminadas = 0;

    for (final publicacion in publicaciones) {
      final syncedAt = publicacion.syncedAt;
      if (syncedAt == null) continue;
      // Fix: mismo id que arma GuardarPublicacionSeguimientoUseCase al encolar.
      final id = 'seguimiento_${publicacion.id}';
      if (pendientesIds.contains(id)) continue;
      if (ahora.difference(syncedAt) < retencion) continue;

      await _seguimiento.eliminar(publicacion.id);
      eliminadas++;
    }

    if (eliminadas > 0) {
      _logger.info(
        'Purgadas $eliminadas publicaciones de seguimiento completadas '
        '(>${retencion.inDays}d desde sincronizado)',
        tag: 'PurgeSeguimiento',
      );
    }
    return eliminadas;
  }
}
