import 'package:skala/core/error/app_exception.dart';
import 'package:skala/data/local/app_database.dart';
import 'package:skala/data/local/app_database_user_schema.dart';
import 'package:skala/data/seguimiento/mappers/seguimiento_obra_mapper.dart';
import 'package:skala/domain/entities/seguimiento/seguimiento_obra.dart';

// Fix: cache por obra y por remisión del último listado remoto (sin internet),
// ahora en SQLite (antes una clave de prefs por obra/remisión).
class SeguimientoObraLocalDatasource {
  SeguimientoObraLocalDatasource(this._db);

  final AppDatabase _db;

  static const String _table = AppDatabaseUserSchema.tableSeguimientosObra;
  static const String _projectScope = 'obra';
  static const String _remisionScope = 'remision';

  Future<List<SeguimientoObra>> fetchByProject(String projectCode) =>
      _read(_projectScope, projectCode);

  Future<void> replaceByProject(
    String projectCode,
    List<SeguimientoObra> items,
  ) => _write(_projectScope, projectCode, items);

  Future<List<SeguimientoObra>> fetchByRemision(String remisionCode) =>
      _read(_remisionScope, remisionCode);

  Future<void> replaceByRemision(
    String remisionCode,
    List<SeguimientoObra> items,
  ) => _write(_remisionScope, remisionCode, items);

  Future<List<SeguimientoObra>> _read(String scope, String scopeCode) async {
    try {
      final database = await _db.database;
      final rows = await database.query(
        _table,
        where: 'scope = ? AND scope_code = ?',
        whereArgs: [scope, scopeCode],
        orderBy: 'id ASC',
      );
      return rows
          .map((row) => SeguimientoObraMapper.fromJson(Map.of(row)))
          .toList();
    } catch (e) {
      throw StorageException(
        'No se pudieron leer los seguimientos guardados',
        cause: e,
      );
    }
  }

  // Fix: reemplazo solo de esa obra/remisión, en una transacción.
  Future<void> _write(
    String scope,
    String scopeCode,
    List<SeguimientoObra> items,
  ) async {
    try {
      final database = await _db.database;
      await database.transaction((txn) async {
        await txn.delete(
          _table,
          where: 'scope = ? AND scope_code = ?',
          whereArgs: [scope, scopeCode],
        );
        final batch = txn.batch();
        for (final item in items) {
          batch.insert(_table, {
            ...SeguimientoObraMapper.toJson(item),
            'scope': scope,
            'scope_code': scopeCode,
          });
        }
        await batch.commit(noResult: true);
      });
    } catch (e) {
      throw StorageException(
        'No se pudieron guardar los seguimientos',
        cause: e,
      );
    }
  }
}
