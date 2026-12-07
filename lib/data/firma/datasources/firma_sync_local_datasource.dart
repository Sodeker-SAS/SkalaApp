import 'package:sqflite/sqflite.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/data/firma/mappers/firma_registrada_local_mapper.dart';
import 'package:skala/data/local/app_database.dart';
import 'package:skala/domain/entities/firma_registrada.dart';
import 'package:skala/domain/entities/tipo_firma_remision.dart';

// Fix: firmas registradas por remisión en SQLite (antes una clave de prefs
// por remisión y tipo).
class FirmaSyncLocalDatasource {
  FirmaSyncLocalDatasource(this._db);

  final AppDatabase _db;

  static const _whereKey = 'codigo_key = ? AND tipo = ?';

  // Fix: replace = mismo efecto que sobrescribir la clave de prefs.
  Future<void> guardar(FirmaRegistrada firma) async {
    try {
      final database = await _db.database;
      await database.insert(
        FirmaRegistradaLocalMapper.table,
        FirmaRegistradaLocalMapper.toRow(firma),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      throw StorageException('No se pudo guardar la firma', cause: e);
    }
  }

  Future<void> marcarSincronizado(
    String codigoRemision,
    TipoFirmaRemision tipo,
  ) async {
    try {
      final database = await _db.database;
      await database.update(
        FirmaRegistradaLocalMapper.table,
        {'synced_at': DateTime.now().toIso8601String()},
        where: _whereKey,
        whereArgs: [FirmaRegistradaLocalMapper.key(codigoRemision), tipo.name],
      );
    } catch (e) {
      throw StorageException(
        'No se pudo marcar la firma como sincronizada',
        cause: e,
      );
    }
  }

  Future<List<FirmaRegistrada>> listar() async {
    try {
      final database = await _db.database;
      final rows = await database.query(FirmaRegistradaLocalMapper.table);
      return rows
          .map(FirmaRegistradaLocalMapper.fromRow)
          .whereType<FirmaRegistrada>()
          .toList();
    } catch (e) {
      throw StorageException('No se pudo listar firmas guardadas', cause: e);
    }
  }

  Future<void> eliminar(String codigoRemision, TipoFirmaRemision tipo) async {
    try {
      final database = await _db.database;
      await database.delete(
        FirmaRegistradaLocalMapper.table,
        where: _whereKey,
        whereArgs: [FirmaRegistradaLocalMapper.key(codigoRemision), tipo.name],
      );
    } catch (e) {
      throw StorageException('No se pudo eliminar la firma', cause: e);
    }
  }
}
