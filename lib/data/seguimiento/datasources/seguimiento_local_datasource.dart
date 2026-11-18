import 'dart:io';
import 'dart:typed_data';

import 'package:sqflite/sqflite.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/data/local/app_database.dart';
import 'package:skala/data/seguimiento/mappers/publicacion_seguimiento_local_mapper.dart';
import 'package:skala/domain/entities/seguimiento/publicacion_seguimiento.dart';

// Fix: publicaciones de seguimiento en SQLite (antes una lista JSON en prefs).
class SeguimientoLocalDatasource {
  SeguimientoLocalDatasource(this._db);

  final AppDatabase _db;

  Future<List<PublicacionSeguimiento>> fetchPublicaciones() async {
    return _leerTodas();
  }

  Future<List<PublicacionSeguimiento>> fetchPublicacionesPorRemision(
    String codigoRemision,
  ) async {
    final todas = await _leerTodas();
    return todas.where((p) => p.perteneceARemision(codigoRemision)).toList();
  }

  Future<PublicacionSeguimiento> guardarPublicacion(
    PublicacionSeguimiento publicacion,
  ) async {
    try {
      final database = await _db.database;
      // Fix: replace le asigna un seq nuevo → queda primera al leer (seq DESC),
      // como el insert(0) de la lista en prefs.
      await database.insert(
        PublicacionSeguimientoLocalMapper.table,
        PublicacionSeguimientoLocalMapper.toRow(publicacion),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      return publicacion;
    } catch (e) {
      throw StorageException(
        'No se pudo guardar la publicación de seguimiento',
        cause: e,
      );
    }
  }

  Future<void> marcarSincronizado(String id) async {
    try {
      final database = await _db.database;
      await database.update(
        PublicacionSeguimientoLocalMapper.table,
        {'synced_at': DateTime.now().toIso8601String()},
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      throw StorageException(
        'No se pudo marcar la publicación como sincronizada',
        cause: e,
      );
    }
  }

  // Fix: soporte purga — elimina una publicación ya confirmada y fuera de retención.
  Future<void> eliminar(String id) async {
    try {
      final database = await _db.database;
      await database.delete(
        PublicacionSeguimientoLocalMapper.table,
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      throw StorageException(
        'No se pudo eliminar la publicación de seguimiento',
        cause: e,
      );
    }
  }

  // Fix: más reciente primero — mismo orden que tenía la lista en prefs.
  Future<List<PublicacionSeguimiento>> _leerTodas() async {
    try {
      final database = await _db.database;
      final rows = await database.query(
        PublicacionSeguimientoLocalMapper.table,
        orderBy: 'seq DESC',
      );
      return rows.map(PublicacionSeguimientoLocalMapper.fromRow).toList();
    } catch (e) {
      throw StorageException(
        'No se pudieron leer las publicaciones de seguimiento',
        cause: e,
      );
    }
  }

  Future<Uint8List> leerImagenLocal(String ruta) async {
    try {
      return await File(ruta).readAsBytes();
    } catch (e) {
      throw StorageException(
        'No se pudo leer la imagen de seguimiento',
        cause: e,
      );
    }
  }
}
