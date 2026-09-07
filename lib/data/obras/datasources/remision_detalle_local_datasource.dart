import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/data/local/app_database.dart';
import 'package:skala/data/obras/mappers/remision_detalle_local_mapper.dart';
import 'package:skala/data/obras/mappers/remision_detalle_mapper.dart';

// Fix: persistir encabezado + líneas por consecutivo; sin UI.
class RemisionDetalleLocalDatasource {
  RemisionDetalleLocalDatasource(this._db, {AppLogger? logger})
    : _logger = logger ?? AppLogger.instance;

  final AppDatabase _db;
  final AppLogger _logger;

  Future<RemisionDetalleMapped?> fetchByConsecutivo(String consecutivo) async {
    final codigo = consecutivo.trim();
    if (codigo.isEmpty) return null;

    try {
      final database = await _db.database;
      final encabezados = await database.query(
        RemisionDetalleLocalMapper.tableEncabezado,
        where: 'consecutivo = ?',
        whereArgs: [codigo],
        limit: 1,
      );
      if (encabezados.isEmpty) return null;

      final lineas = await database.query(
        RemisionDetalleLocalMapper.tableLineas,
        where: 'consecutivo_remision = ?',
        whereArgs: [codigo],
      );

      return RemisionDetalleLocalMapper.toMapped(
        general: RemisionDetalleLocalMapper.encabezadoFromRow(
          encabezados.first,
        ),
        detalles: lineas.map(RemisionDetalleLocalMapper.lineaFromRow).toList(),
      );
    } catch (e, st) {
      _logger.error(
        'Error leyendo detalle local',
        error: e,
        stackTrace: st,
        tag: 'RemisionDetalleLocal',
      );
      throw StorageException('No se pudo leer detalle offline', cause: e);
    }
  }

  Future<void> replaceDetalle(
    String consecutivo,
    RemisionDetalleMapped mapped,
  ) async {
    final codigo = consecutivo.trim();
    if (codigo.isEmpty) return;

    try {
      final database = await _db.database;
      final syncedAt = DateTime.now().toIso8601String();
      await database.transaction((txn) async {
        await txn.delete(
          RemisionDetalleLocalMapper.tableEncabezado,
          where: 'consecutivo = ?',
          whereArgs: [codigo],
        );
        await txn.delete(
          RemisionDetalleLocalMapper.tableLineas,
          where: 'consecutivo_remision = ?',
          whereArgs: [codigo],
        );
        await txn.insert(
          RemisionDetalleLocalMapper.tableEncabezado,
          RemisionDetalleLocalMapper.encabezadoToRow(
            codigo,
            mapped.general,
            syncedAt: syncedAt,
          ),
        );
        final batch = txn.batch();
        for (final linea in mapped.detalles) {
          batch.insert(
            RemisionDetalleLocalMapper.tableLineas,
            RemisionDetalleLocalMapper.lineaToRow(
              codigo,
              linea,
              syncedAt: syncedAt,
            ),
          );
        }
        await batch.commit(noResult: true);
      });
      _logger.info(
        'Cache detalle $codigo: ${mapped.detalles.length} líneas',
        tag: 'RemisionDetalleLocal',
      );
    } catch (e, st) {
      _logger.error(
        'Error guardando detalle local',
        error: e,
        stackTrace: st,
        tag: 'RemisionDetalleLocal',
      );
      throw StorageException('No se pudo guardar detalle offline', cause: e);
    }
  }
}
