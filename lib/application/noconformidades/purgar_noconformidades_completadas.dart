import 'package:skala/core/config/retention_config.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domain/entities/estado_noconformidad.dart';
import 'package:skala/domain/repositories/noconformidad_repository.dart';
import 'package:skala/domain/repositories/pending_sync_repository.dart';

class PurgarNoconformidadesCompletadasUseCase {
  PurgarNoconformidadesCompletadasUseCase(
    this._repository,
    this._pending, {
    this.retencion = purgeRetention,
    AppLogger? logger,
  }) : _logger = logger ?? AppLogger.instance;

  final NoconformidadRepository _repository;
  final PendingSyncRepository _pending;
  final Duration retencion;
  final AppLogger _logger;

  Future<int> call() async {
    final noconformidades = await _repository.fetchAll();
    if (noconformidades.isEmpty) return 0;

    final pendientesIds = (await _pending.listPending())
        .map((e) => e.id)
        .toSet();
    final ahora = DateTime.now();
    var eliminadas = 0;

    for (final nc in noconformidades) {
      if (nc.estado != EstadoNoconformidad.resuelto) continue;
      final syncedAt = nc.syncedAt;
      if (syncedAt == null) continue;
      if (pendientesIds.contains('noconformidad_${nc.op}')) continue;
      if (ahora.difference(syncedAt) < retencion) continue;

      await _repository.eliminar(nc.op);
      eliminadas++;
    }

    if (eliminadas > 0) {
      _logger.info(
        'Purgadas $eliminadas no conformidades completadas (>${retencion.inDays}d desde sincronizado)',
        tag: 'PurgeNoconformidad',
      );
    }
    return eliminadas;
  }
}
