import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/data/local/app_database.dart';
import 'package:skala/data/sync/mappers/pending_sync_local_mapper.dart';
import 'package:skala/domain/repositories/pending_sync_repository.dart';

// Fix: cola de envíos offline en SQLite (antes una lista JSON en prefs);
// sin UI ni HTTP. Misma interfaz list/saveAll que usa PendingSyncRepositoryImpl.
class PendingSyncLocalDatasource {
  PendingSyncLocalDatasource(this._db, {AppLogger? logger})
    : _logger = logger ?? AppLogger.instance;

  final AppDatabase _db;
  final AppLogger _logger;

  Future<List<PendingSyncEntry>> list() async {
    try {
      final database = await _db.database;
      // Fix: orden FIFO por seq, igual que el orden de la lista en prefs.
      final rows = await database.query(
        PendingSyncLocalMapper.table,
        orderBy: 'seq ASC',
      );
      return rows
          .map(PendingSyncLocalMapper.fromRow)
          .where((e) => e.id.isNotEmpty && e.type.isNotEmpty)
          .toList();
    } catch (e, st) {
      _logger.error(
        'No se pudo leer cola pending',
        error: e,
        stackTrace: st,
        tag: 'PendingSync',
      );
      throw StorageException('No se pudo leer la cola offline', cause: e);
    }
  }

  // Fix: reemplazo completo en una transacción (mismo contrato que prefs):
  // si falla a medias, la cola anterior queda intacta.
  Future<void> saveAll(List<PendingSyncEntry> entries) async {
    try {
      final database = await _db.database;
      await database.transaction((txn) async {
        await txn.delete(PendingSyncLocalMapper.table);
        final batch = txn.batch();
        for (final entry in entries) {
          batch.insert(
            PendingSyncLocalMapper.table,
            PendingSyncLocalMapper.toRow(entry),
          );
        }
        await batch.commit(noResult: true);
      });
    } catch (e, st) {
      _logger.error(
        'No se pudo guardar cola pending',
        error: e,
        stackTrace: st,
        tag: 'PendingSync',
      );
      throw StorageException('No se pudo guardar la cola offline', cause: e);
    }
  }
}
