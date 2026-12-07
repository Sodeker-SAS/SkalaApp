import 'package:skala/core/config/retention_config.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domain/repositories/firma_repository.dart';
import 'package:skala/domain/repositories/pending_sync_repository.dart';

class PurgarFirmasCompletadasUseCase {
  PurgarFirmasCompletadasUseCase(
    this._firma,
    this._pending, {
    this.retencion = purgeRetention,
    AppLogger? logger,
  }) : _logger = logger ?? AppLogger.instance;

  final FirmaRepository _firma;
  final PendingSyncRepository _pending;
  final Duration retencion;
  final AppLogger _logger;

  Future<int> call() async {
    final firmas = await _firma.listarFirmasGuardadas();
    if (firmas.isEmpty) return 0;

    final pendientesIds = (await _pending.listPending())
        .map((e) => e.id)
        .toSet();

    final ahora = DateTime.now();
    var eliminadas = 0;

    for (final firma in firmas) {
      final syncedAt = firma.syncedAt;
      if (syncedAt == null) continue;
      // Fix: mismo id que arma EnviarFirimaRemision al encolar.
      final id = 'firma_${firma.codigoRemision}_${firma.tipo.name}';
      if (pendientesIds.contains(id)) continue;
      if (ahora.difference(syncedAt) < retencion) continue;

      await _firma.eliminar(firma.codigoRemision, firma.tipo);
      eliminadas++;
    }

    if (eliminadas > 0) {
      _logger.info(
        'Purgadas $eliminadas firmas completadas '
        '(>${retencion.inDays}d desde sincronizado)',
        tag: 'PurgeFirma',
      );
    }
    return eliminadas;
  }
}
