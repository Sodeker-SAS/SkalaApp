import 'package:skala/core/error/app_exception.dart';
import 'package:skala/data/local/app_database.dart';
import 'package:skala/data/local/app_database_user_schema.dart';
import 'package:skala/data/noconformidades/mappers/novedad_instalacion_mapper.dart';
import 'package:skala/domain/entities/noconformidad/novedad_instalacion.dart';

// Fix: cache SQLite del GET /novedades/instalacion por orden de producción;
// antes no se guardaba y sin red el tab de NC quedaba vacío.
class NovedadInstalacionLocalDatasource {
  NovedadInstalacionLocalDatasource(this._db);

  final AppDatabase _db;

  static const String _table = AppDatabaseUserSchema.tableNovedadesInstalacion;

  Future<List<NovedadInstalacion>> fetchByProductionOrder(
    String productionOrder,
  ) async {
    try {
      final database = await _db.database;
      final rows = await database.query(
        _table,
        where: 'query_key = ?',
        whereArgs: [productionOrder.trim()],
        orderBy: 'id ASC',
      );
      return rows
          .map((row) => NovedadInstalacionMapper.fromJson(Map.of(row)))
          .toList();
    } catch (e) {
      throw StorageException(
        'No se pudieron leer las no conformidades guardadas',
        cause: e,
      );
    }
  }

  // Fix: reemplazo solo de esa OP, en una transacción.
  Future<void> replaceByProductionOrder(
    String productionOrder,
    List<NovedadInstalacion> items,
  ) async {
    final queryKey = productionOrder.trim();
    try {
      final database = await _db.database;
      await database.transaction((txn) async {
        await txn.delete(_table, where: 'query_key = ?', whereArgs: [queryKey]);
        final batch = txn.batch();
        for (final item in items) {
          batch.insert(_table, {
            ...NovedadInstalacionMapper.toJson(item),
            'query_key': queryKey,
          });
        }
        await batch.commit(noResult: true);
      });
    } catch (e) {
      throw StorageException(
        'No se pudieron guardar las no conformidades',
        cause: e,
      );
    }
  }
}
