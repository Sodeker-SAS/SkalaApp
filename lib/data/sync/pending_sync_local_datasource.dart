import 'package:sqflite/sqflite.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/data/local/app_database.dart';
import 'package:skala/data/sync/mappers/pending_sync_local_mapper.dart';
import 'package:skala/domain/repositories/pending_sync_repository.dart';

// Fix: cola de envíos offline en SQLite (antes una lista JSON en prefs);
// sin UI ni HTTP.
// Fix: antes saveAll borraba toda la tabla y la reescribía; si la app y
// WorkManager (otro isolate, otro candado en memoria) lo hacían a la vez, uno
// pisaba lo que el otro acababa de escribir y se perdían entradas. Ahora cada
// operación toca solo su fila en una sentencia atómica de SQLite.
class PendingSyncLocalDatasource {
  PendingSyncLocalDatasource(this._db, {AppLogger? logger})
    : _logger = logger ?? AppLogger.instance;

  final AppDatabase _db;
  final AppLogger _logger;

  // Mismo filtro que list(): filas sin id o tipo no cuentan como pendientes.
  static const _validRowsWhere = "id <> '' AND type <> ''";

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

  // Fix: inserta o reemplaza solo la fila de ese id. REPLACE borra la fila
  // anterior y crea una nueva (nuevo seq), así que la entrada pasa al final de
  // la cola, igual que hacía el enqueue anterior.
  Future<void> upsert(PendingSyncEntry entry) async {
    try {
      final database = await _db.database;
      await database.insert(
        PendingSyncLocalMapper.table,
        PendingSyncLocalMapper.toRow(entry),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e, st) {
      _logger.error(
        'No se pudo guardar entrada pending ${entry.id}',
        error: e,
        stackTrace: st,
        tag: 'PendingSync',
      );
      throw StorageException('No se pudo guardar en la cola offline', cause: e);
    }
  }

  // Fix: borra solo si la fila sigue siendo la versión enviada (mismo
  // created_at). Si el usuario guardó una versión nueva con el mismo id
  // mientras se enviaba la anterior, se conserva para el próximo flush.
  Future<bool> deleteIfUnchanged(PendingSyncEntry entry) async {
    try {
      final database = await _db.database;
      final deleted = await database.delete(
        PendingSyncLocalMapper.table,
        where: 'id = ? AND created_at = ?',
        whereArgs: [entry.id, entry.createdAtIso],
      );
      return deleted > 0;
    } catch (e, st) {
      _logger.error(
        'No se pudo quitar entrada pending ${entry.id}',
        error: e,
        stackTrace: st,
        tag: 'PendingSync',
      );
      throw StorageException('No se pudo actualizar la cola offline', cause: e);
    }
  }

  // Fix: cuenta en SQL sin leer las filas (antes cargaba todos los payloads,
  // fotos incluidas, solo para saber cuántos había).
  Future<int> count() async {
    try {
      final database = await _db.database;
      final result = await database.rawQuery(
        'SELECT COUNT(*) AS total FROM ${PendingSyncLocalMapper.table} '
        'WHERE $_validRowsWhere',
      );
      return Sqflite.firstIntValue(result) ?? 0;
    } catch (e, st) {
      _logger.error(
        'No se pudo contar cola pending',
        error: e,
        stackTrace: st,
        tag: 'PendingSync',
      );
      throw StorageException('No se pudo leer la cola offline', cause: e);
    }
  }
}
