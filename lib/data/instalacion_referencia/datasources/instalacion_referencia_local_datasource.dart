import 'dart:convert';

import 'package:skala/core/error/app_exception.dart';
import 'package:skala/data/local/app_database.dart';
import 'package:skala/data/local/app_database_schema.dart';

/// Caché SQLite de instalación por referencia: guarda el `data` del API por
/// consulta para trabajar sin red con la última carga.
class InstalacionReferenciaLocalDatasource {
  InstalacionReferenciaLocalDatasource(this._db);

  final AppDatabase _db;

  static const String _table =
      AppDatabaseSchema.tableInstalacionReferenciaCache;

  static String referencesKey(String obraCode) =>
      'refs:${obraCode.trim().toLowerCase()}';

  static String unitsKey(String obraCode, int? contractItemId) =>
      'units:${obraCode.trim().toLowerCase()}:${contractItemId ?? 'sin'}';

  /// La lista guardada, o null si esa consulta nunca se cargó.
  Future<List<dynamic>?> read(String key) async {
    try {
      final database = await _db.database;
      final rows = await database.query(
        _table,
        columns: ['payload_json'],
        where: 'query_key = ?',
        whereArgs: [key],
        limit: 1,
      );
      if (rows.isEmpty) return null;
      final decoded = jsonDecode(rows.first['payload_json'] as String? ?? '');
      return decoded is List ? decoded : null;
    } catch (e) {
      throw StorageException(
        'No se pudo leer la instalación guardada',
        cause: e,
      );
    }
  }

  Future<void> write(String key, List<dynamic> data) async {
    try {
      final database = await _db.database;
      await database.rawInsert(
        'INSERT OR REPLACE INTO $_table (query_key, payload_json, synced_at) '
        'VALUES (?, ?, ?)',
        [key, jsonEncode(data), DateTime.now().toIso8601String()],
      );
    } catch (e) {
      throw StorageException(
        'No se pudo guardar la instalación en local',
        cause: e,
      );
    }
  }
}
