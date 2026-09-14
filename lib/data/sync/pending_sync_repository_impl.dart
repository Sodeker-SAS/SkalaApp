import 'package:skala/core/network/offline_mode_store.dart';
import 'package:skala/data/sync/pending_sync_local_datasource.dart';
import 'package:skala/domain/repositories/pending_sync_repository.dart';

// Fix: repo de cola local; notifica contador a OfflineModeStore para el icono.
class PendingSyncRepositoryImpl implements PendingSyncRepository {
  PendingSyncRepositoryImpl(this._local, this._offline);

  final PendingSyncLocalDatasource _local;
  final OfflineModeStore _offline;

  @override
  Future<List<PendingSyncEntry>> listPending() => _local.list();

  @override
  Future<void> enqueue(PendingSyncEntry entry) async {
    final current = await _local.list();
    final withoutDup = current.where((e) => e.id != entry.id).toList();
    withoutDup.add(entry);
    await _local.saveAll(withoutDup);
    _offline.setPendingLocalCount(withoutDup.length);
  }

  @override
  Future<void> remove(String id) async {
    final current = await _local.list();
    final next = current.where((e) => e.id != id).toList();
    await _local.saveAll(next);
    _offline.setPendingLocalCount(next.length);
  }

  @override
  Future<int> count() async {
    final list = await _local.list();
    _offline.setPendingLocalCount(list.length);
    return list.length;
  }
}
