import 'package:skala/core/error/app_exception.dart';
import 'package:skala/data/local/app_database.dart';
import 'package:skala/data/obras/mappers/recepcion_local_mapper.dart';
import 'package:skala/domain/entities/recepcion_registrada.dart';

// Fix: cantidades recibidas y observación en SQLite (antes claves de prefs).
class RecepcionLocalDatasource {
  RecepcionLocalDatasource(this._db);

  final AppDatabase _db;

  // Fix: guardar no toca synced_at (en prefs era una clave aparte que se
  // conservaba al volver a guardar la recepción).
  Future<void> guardar(RecepcionRegistrada recepcion) async {
    try {
      final database = await _db.database;
      final codigoKey = RecepcionLocalMapper.key(recepcion.codigoRemision);
      await database.transaction((txn) async {
        final updated = await txn.update(
          RecepcionLocalMapper.table,
          {
            'codigo_remision': recepcion.codigoRemision,
            'observacion': recepcion.observacion,
          },
          where: 'codigo_key = ?',
          whereArgs: [codigoKey],
        );
        if (updated == 0) {
          await txn.insert(RecepcionLocalMapper.table, {
            'codigo_key': codigoKey,
            'codigo_remision': recepcion.codigoRemision,
            'observacion': recepcion.observacion,
          });
        }
        await txn.delete(
          RecepcionLocalMapper.etiquetasTable,
          where: 'codigo_key = ?',
          whereArgs: [codigoKey],
        );
        final batch = txn.batch();
        for (final etiqueta in recepcion.etiquetas) {
          batch.insert(
            RecepcionLocalMapper.etiquetasTable,
            RecepcionLocalMapper.etiquetaToRow(codigoKey, etiqueta),
          );
        }
        await batch.commit(noResult: true);
      });
    } catch (e) {
      throw StorageException('No se pudo guardar la recepción', cause: e);
    }
  }

  Future<RecepcionRegistrada?> leer(String codigoRemision) async {
    try {
      final database = await _db.database;
      final codigoKey = RecepcionLocalMapper.key(codigoRemision);
      final headers = await database.query(
        RecepcionLocalMapper.table,
        where: 'codigo_key = ?',
        whereArgs: [codigoKey],
        limit: 1,
      );
      if (headers.isEmpty) return null;
      final etiquetaRows = await database.query(
        RecepcionLocalMapper.etiquetasTable,
        where: 'codigo_key = ?',
        whereArgs: [codigoKey],
        orderBy: 'id ASC',
      );
      return RecepcionLocalMapper.fromRows(
        codigoRemision,
        headers.first,
        etiquetaRows,
      );
    } catch (e) {
      throw StorageException('No se pudo leer la recepción', cause: e);
    }
  }

  Future<void> marcarSincronizado(String codigoRemision) async {
    try {
      final database = await _db.database;
      await database.update(
        RecepcionLocalMapper.table,
        {'synced_at': DateTime.now().toIso8601String()},
        where: 'codigo_key = ?',
        whereArgs: [RecepcionLocalMapper.key(codigoRemision)],
      );
    } catch (e) {
      throw StorageException(
        'No se pudo marcar la recepción como sincronizada',
        cause: e,
      );
    }
  }

  // Fix: devuelve la clave normalizada (minúsculas), igual que el prefijo de prefs.
  Future<List<String>> listarRemisionesGuardadas() async {
    try {
      final database = await _db.database;
      final rows = await database.query(
        RecepcionLocalMapper.table,
        columns: ['codigo_key'],
      );
      return rows.map((row) => (row['codigo_key'] as String?) ?? '').toList();
    } catch (e) {
      throw StorageException(
        'No se pudo listar recepciones guardadas',
        cause: e,
      );
    }
  }

  Future<void> eliminar(String codigoRemision) async {
    try {
      final database = await _db.database;
      final codigoKey = RecepcionLocalMapper.key(codigoRemision);
      await database.transaction((txn) async {
        await txn.delete(
          RecepcionLocalMapper.etiquetasTable,
          where: 'codigo_key = ?',
          whereArgs: [codigoKey],
        );
        await txn.delete(
          RecepcionLocalMapper.table,
          where: 'codigo_key = ?',
          whereArgs: [codigoKey],
        );
      });
    } catch (e) {
      throw StorageException('No se pudo eliminar la recepción', cause: e);
    }
  }
}
