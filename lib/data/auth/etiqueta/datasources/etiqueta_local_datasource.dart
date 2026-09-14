import 'package:sqflite/sqflite.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/data/auth/etiqueta/mappers/etiqueta_local_mapper.dart';
import 'package:skala/data/local/app_database.dart';
import 'package:skala/domain/entities/etiqueta.dart';

// Fix: CRUD SQLite de etiquetas escaneadas; sin HTTP ni UI (antes no existía cache).
class EtiquetaLocalDatasource {
  EtiquetaLocalDatasource(this._db, {AppLogger? logger})
    : _logger = logger ?? AppLogger.instance;

  final AppDatabase _db;
  final AppLogger _logger;

  Future<Etiqueta?> fetchByCode(String codigo) async {
    final code = codigo.trim();
    if (code.isEmpty) return null;

    try {
      final database = await _db.database;
      final rows = await database.query(
        EtiquetaLocalMapper.table,
        where: 'codigo_producto = ?',
        whereArgs: [code],
        limit: 1,
      );
      if (rows.isEmpty) return null;
      return EtiquetaLocalMapper.fromRow(rows.first);
    } catch (e, st) {
      _logger.error(
        'Error leyendo etiqueta local',
        error: e,
        stackTrace: st,
        tag: 'EtiquetaLocal',
      );
      throw StorageException('No se pudo leer la etiqueta offline', cause: e);
    }
  }

  /// Fix: upsert por codigo_producto; cachea el último escaneo exitoso.
  Future<void> guardar(Etiqueta etiqueta) async {
    try {
      final database = await _db.database;
      final syncedAt = DateTime.now().toIso8601String();
      await database.insert(
        EtiquetaLocalMapper.table,
        EtiquetaLocalMapper.toRow(etiqueta, syncedAt: syncedAt),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      _logger.info(
        'Cache etiqueta ${etiqueta.codigoProducto} guardada',
        tag: 'EtiquetaLocal',
      );
    } catch (e, st) {
      _logger.error(
        'Error guardando etiqueta local',
        error: e,
        stackTrace: st,
        tag: 'EtiquetaLocal',
      );
      throw StorageException(
        'No se pudo guardar la etiqueta offline',
        cause: e,
      );
    }
  }
}
