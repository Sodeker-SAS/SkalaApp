import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/data/local/app_database.dart';
import 'package:skala/data/obras/mappers/remision_conductor_local_mapper.dart';
import 'package:skala/data/obras/mappers/remision_local_mapper.dart';
import 'package:skala/domain/entities/remision.dart';

class RemisionesLocalDatasource {
  RemisionesLocalDatasource(this._db, {AppLogger? logger})
    : _logger = logger ?? AppLogger.instance;

  final AppDatabase _db;
  final AppLogger _logger;

  Future<List<Remision>> fetchByObra(String consecutivoObra) async {
    try {
      final database = await _db.database;
      final rows = await database.query(
        RemisionLocalMapper.table,
        where: 'consecutivo_obra = ?',
        whereArgs: [consecutivoObra.trim()],
      );
      return rows.map(RemisionLocalMapper.fromRow).toList();
    } catch (e, st) {
      _logger.error(
        'Error leyendo remisiones locales',
        error: e,
        stackTrace: st,
        tag: 'RemisionesLocal',
      );
      throw StorageException('No se pudo leer remisiones offline', cause: e);
    }
  }

  /// Fix: reemplazo solo de esa obra (preserva cache de otros contratos).
  Future<void> replaceForObra(
    String consecutivoObra,
    List<Remision> remisiones,
  ) async {
    final obra = consecutivoObra.trim();
    if (obra.isEmpty) return;

    try {
      final database = await _db.database;
      final syncedAt = DateTime.now().toIso8601String();
      var inserted = 0;
      await database.transaction((txn) async {
        await txn.delete(
          RemisionLocalMapper.table,
          where: 'consecutivo_obra = ?',
          whereArgs: [obra],
        );
        final batch = txn.batch();
        for (final remision in remisiones) {
          if (remision.codigoRemision.trim().isEmpty) continue;
          batch.insert(
            RemisionLocalMapper.table,
            RemisionLocalMapper.toRow(
              remision,
              consecutivoObra: obra,
              syncedAt: syncedAt,
            ),
          );
          inserted++;
        }
        await batch.commit(noResult: true);
      });
      _logger.info(
        'Cache remisiones obra=$obra: $inserted insertadas '
        '(de ${remisiones.length} remotas)',
        tag: 'RemisionesLocal',
      );
    } catch (e, st) {
      _logger.error(
        'Error guardando remisiones locales',
        error: e,
        stackTrace: st,
        tag: 'RemisionesLocal',
      );
      throw StorageException('No se pudo guardar remisiones offline', cause: e);
    }
  }

  Future<List<Remision>> fetchByConductor(String identificacion) async {
    try {
      final database = await _db.database;
      final rows = await database.query(
        RemisionConductorLocalMapper.table,
        where: 'identificacion_conductor = ?',
        whereArgs: [identificacion.trim()],
      );
      return rows.map(RemisionConductorLocalMapper.fromRow).toList();
    } catch (e, st) {
      _logger.error(
        'Error leyendo remisiones locales por conductor',
        error: e,
        stackTrace: st,
        tag: 'RemisionesLocal',
      );
      throw StorageException('No se pudo leer remisiones offline', cause: e);
    }
  }

  // Fix: remisión del conductor por código (nombre de obra/fecha para el push).
  Future<Remision?> findConductorRemisionByCode(String remisionCode) async {
    try {
      final database = await _db.database;
      final rows = await database.query(
        RemisionConductorLocalMapper.table,
        where: 'consecutivo = ?',
        whereArgs: [remisionCode.trim()],
        limit: 1,
      );
      if (rows.isEmpty) return null;
      return RemisionConductorLocalMapper.fromRow(rows.first);
    } catch (e, st) {
      _logger.error(
        'Error leyendo remisión local por código',
        error: e,
        stackTrace: st,
        tag: 'RemisionesLocal',
      );
      throw StorageException('No se pudo leer la remisión offline', cause: e);
    }
  }

  /// Fix: reemplazo solo de ese conductor (preserva cache de otros conductores).
  Future<void> replaceForConductor(
    String identificacion,
    List<Remision> remisiones,
  ) async {
    final id = identificacion.trim();
    if (id.isEmpty) return;

    try {
      final database = await _db.database;
      final syncedAt = DateTime.now().toIso8601String();
      var inserted = 0;
      await database.transaction((txn) async {
        await txn.delete(
          RemisionConductorLocalMapper.table,
          where: 'identificacion_conductor = ?',
          whereArgs: [id],
        );
        final batch = txn.batch();
        for (final remision in remisiones) {
          if (remision.codigoRemision.trim().isEmpty) continue;
          batch.insert(
            RemisionConductorLocalMapper.table,
            RemisionConductorLocalMapper.toRow(
              remision,
              identificacionConductor: id,
              syncedAt: syncedAt,
            ),
          );
          inserted++;
        }
        await batch.commit(noResult: true);
      });
      _logger.info(
        'Cache remisiones conductor=$id: $inserted insertadas '
        '(de ${remisiones.length} remotas)',
        tag: 'RemisionesLocal',
      );
    } catch (e, st) {
      _logger.error(
        'Error guardando remisiones locales por conductor',
        error: e,
        stackTrace: st,
        tag: 'RemisionesLocal',
      );
      throw StorageException('No se pudo guardar remisiones offline', cause: e);
    }
  }
}
