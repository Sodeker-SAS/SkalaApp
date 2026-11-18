import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/core/network/offline_mode_store.dart';
import 'package:skala/data/sync/pending_sync_local_datasource.dart';
import 'package:skala/domain/repositories/pending_sync_repository.dart';

// Fix: repo de cola local; notifica contador a OfflineModeStore para el icono.
class PendingSyncRepositoryImpl implements PendingSyncRepository {
  PendingSyncRepositoryImpl(this._local, this._offline, {AppLogger? logger})
    : _logger = logger ?? AppLogger.instance;

  final PendingSyncLocalDatasource _local;
  final OfflineModeStore _offline;
  final AppLogger _logger;

  // Fix: mantiene en orden las operaciones de este isolate (encolar, quitar,
  // contar) para que el contador del icono no quede desfasado. La integridad
  // entre isolates (app + WorkManager) ya no depende de esto: cada operación
  // es una sentencia de una sola fila en SQLite.
  static Future<void> _tail = Future.value();

  static Future<T> _serialized<T>(Future<T> Function() action) {
    final result = _tail.then((_) => action());
    _tail = result.then((_) {}, onError: (_) {});
    return result;
  }

  @override
  Future<List<PendingSyncEntry>> listPending() => _local.list();

  @override
  Future<void> enqueue(PendingSyncEntry entry) => _serialized(() async {
    await _local.upsert(entry);
    await _refreshCount();
  });

  @override
  Future<void> remove(PendingSyncEntry entry) => _serialized(() async {
    final deleted = await _local.deleteIfUnchanged(entry);
    if (!deleted) {
      // Fix: la entrada cambió (nueva versión con el mismo id) o ya la quitó
      // otro isolate; no se borra nada y la versión nueva sale en el próximo flush.
      _logger.info(
        'Pendiente ${entry.id} cambió durante el envío; se conserva',
        tag: 'PendingSync',
      );
    }
    await _refreshCount();
  });

  @override
  Future<int> count() => _refreshCount();

  Future<int> _refreshCount() async {
    final total = await _local.count();
    _offline.setPendingLocalCount(total);
    return total;
  }
}
