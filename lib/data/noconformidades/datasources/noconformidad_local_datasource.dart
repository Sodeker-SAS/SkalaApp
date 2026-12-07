import 'dart:io';
import 'dart:typed_data';

import 'package:sqflite/sqflite.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/data/local/app_database.dart';
import 'package:skala/data/noconformidades/mappers/noconformidad_local_mapper.dart';
import 'package:skala/domain/entities/noconformidad/noconformidad.dart';

// Fix: no conformidades registradas en SQLite (antes una lista JSON en prefs).
class NoconformidadLocalDatasource {
  NoconformidadLocalDatasource(this._db);

  final AppDatabase _db;

  // Fix: orden de registro por seq (antes: orden de la lista JSON).
  Future<List<Noconformidad>> fetchAll() async {
    try {
      final database = await _db.database;
      final rows = await database.query(
        NoconformidadLocalMapper.table,
        orderBy: 'seq ASC',
      );
      return rows.map(NoconformidadLocalMapper.fromRow).toList();
    } catch (e) {
      throw StorageException('No se pudo leer no conformidades', cause: e);
    }
  }

  // Fix: replace por op = quitar duplicado y agregar al final (seq nuevo).
  Future<void> guardar(Noconformidad item) async {
    try {
      final database = await _db.database;
      await database.insert(
        NoconformidadLocalMapper.table,
        NoconformidadLocalMapper.toRow(item),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      throw StorageException('No se pudo guardar la no conformidad', cause: e);
    }
  }

  Future<void> marcarSincronizado(String op) async {
    try {
      final database = await _db.database;
      await database.update(
        NoconformidadLocalMapper.table,
        {'synced_at': DateTime.now().toIso8601String()},
        where: 'op = ?',
        whereArgs: [op],
      );
    } catch (e) {
      throw StorageException(
        'No se pudo marcar la no conformidad como sincronizada',
        cause: e,
      );
    }
  }

  Future<void> eliminar(String op) async {
    try {
      final database = await _db.database;
      await database.delete(
        NoconformidadLocalMapper.table,
        where: 'op = ?',
        whereArgs: [op],
      );
    } catch (e) {
      throw StorageException('No se pudo eliminar la no conformidad', cause: e);
    }
  }

  Future<Uint8List> leerImagenLocal(String ruta) async {
    try {
      return await File(ruta).readAsBytes();
    } catch (e) {
      throw StorageException(
        'No se pudo leer la imagen de la no conformidad',
        cause: e,
      );
    }
  }
}
