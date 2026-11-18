import 'package:skala/application/sync/sincronizar_cache_lectura.dart';
import 'package:skala/core/logging/app_logger.dart';

typedef LocalPurge = Future<int> Function();

// Refactor: auditoría 2026-09-25 (P2-2) — sync de cache de lectura + purgas
// de registros ya sincronizados; antes vivía en MenuScope.
class EjecutarMantenimientoLocalUseCase {
  EjecutarMantenimientoLocalUseCase({
    required SincronizarCacheLectura syncCache,
    required Map<String, LocalPurge> purges,
    AppLogger? logger,
  }) : _syncCache = syncCache,
       _purges = purges,
       _logger = logger ?? AppLogger.instance;

  final SincronizarCacheLectura _syncCache;
  final Map<String, LocalPurge> _purges;
  final AppLogger _logger;

  // Fix: sync y purgas en paralelo, igual que antes (lanzadas sin await).
  Future<void> call() async {
    await Future.wait([
      _runSync(),
      for (final entry in _purges.entries) _runPurge(entry.key, entry.value),
    ]);
  }

  Future<void> _runSync() async {
    try {
      final result = await _syncCache();
      if (result.skipped) return;
      _logger.info(
        'Sync menú: obras=${result.obras} '
        'sinConsecutivo=${result.omitidasSinConsecutivo}',
        tag: 'SyncCache',
      );
    } catch (e, st) {
      _logger.error(
        'Sync lectura falló',
        error: e,
        stackTrace: st,
        tag: 'SyncCache',
      );
    }
  }

  Future<void> _runPurge(String name, LocalPurge purge) async {
    try {
      final deleted = await purge();
      if (deleted > 0) {
        _logger.info('Purga $name: $deleted eliminadas', tag: 'SyncCache');
      }
    } catch (e, st) {
      _logger.error(
        'Purga $name falló',
        error: e,
        stackTrace: st,
        tag: 'SyncCache',
      );
    }
  }
}
