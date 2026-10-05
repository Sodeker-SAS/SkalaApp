import 'package:sqflite/sqflite.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/data/local/app_database.dart';
import 'package:skala/data/obras/mappers/obra_local_mapper.dart';
import 'package:skala/domain/entities/obra.dart';

// Fix: CRUD SQLite de obras; sin HTTP ni UI.
class ObrasLocalDatasource {
  ObrasLocalDatasource(this._db, {AppLogger? logger})
    : _logger = logger ?? AppLogger.instance;

  final AppDatabase _db;
  final AppLogger _logger;

  Future<List<Obra>> fetchAll() async {
    try {
      final database = await _db.database;
      final rows = await database.query(ObraLocalMapper.table);
      _logger.info(
        'Lectura cache obras: ${rows.length} filas',
        tag: 'ObrasLocal',
      );
      return rows.map(ObraLocalMapper.fromRow).toList();
    } catch (e, st) {
      _logger.error(
        'Error leyendo obras locales',
        error: e,
        stackTrace: st,
        tag: 'ObrasLocal',
      );
      throw StorageException('No se pudo leer obras offline', cause: e);
    }
  }

  // Fix: obras cuya dirección coincide con la del encabezado de una remisión
  // (el API guarda "DIRECCION, CIUDAD" fusionado; se compara normalizado).
  Future<List<Obra>> findByAddress({
    required String address,
    String city = '',
  }) async {
    final target = _normalizeAddress(address);
    if (target.isEmpty) return const [];
    final targetCity = _normalizeAddress(city);
    try {
      final database = await _db.database;
      final rows = await database.query(ObraLocalMapper.table);
      return rows.map(ObraLocalMapper.fromRow).where((obra) {
        final obraAddress = _normalizeAddress(obra.direccion);
        final sameAddress =
            obraAddress == target || obraAddress.startsWith('$target,');
        if (!sameAddress) return false;
        final obraCity = _normalizeAddress(obra.ciudad);
        return targetCity.isEmpty || obraCity.isEmpty || obraCity == targetCity;
      }).toList();
    } catch (e, st) {
      _logger.error(
        'Error buscando obras locales por dirección',
        error: e,
        stackTrace: st,
        tag: 'ObrasLocal',
      );
      throw StorageException('No se pudo buscar la obra offline', cause: e);
    }
  }

  // Fix: consecutivo = PK de la tabla; obras sin consecutivo API (local_*)
  // no se pueden ubicar por código.
  Future<Obra?> findByCode(String code) async {
    final key = code.trim();
    if (key.isEmpty) return null;
    try {
      final database = await _db.database;
      final rows = await database.query(
        ObraLocalMapper.table,
        where: 'consecutivo = ?',
        whereArgs: [key],
        limit: 1,
      );
      if (rows.isEmpty) return null;
      return ObraLocalMapper.fromRow(rows.first);
    } catch (e, st) {
      _logger.error(
        'Error buscando obra local por código',
        error: e,
        stackTrace: st,
        tag: 'ObrasLocal',
      );
      throw StorageException('No se pudo buscar la obra offline', cause: e);
    }
  }

  static String _normalizeAddress(String value) =>
      value.trim().toUpperCase().replaceAll(RegExp(r'\s+'), ' ');

  /// Fix: reemplazo atómico tras sync remoto (evita duplicados / lista a medias).
  Future<void> replaceAll(List<Obra> obras) async {
    try {
      final database = await _db.database;
      final syncedAt = DateTime.now().toIso8601String();
      var inserted = 0;
      await database.transaction((txn) async {
        await txn.delete(ObraLocalMapper.table);
        final batch = txn.batch();
        for (var i = 0; i < obras.length; i++) {
          final obra = obras[i];
          final key = ObraLocalMapper.cacheKey(obra, index: i);
          batch.insert(
            ObraLocalMapper.table,
            ObraLocalMapper.toRow(obra, syncedAt: syncedAt, cacheKey: key),
            // Fix: no tumbar todo el batch por un UNIQUE residual.
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
          inserted++;
        }
        await batch.commit(noResult: true);
      });
      _logger.info(
        'Cache obras: $inserted insertadas (de ${obras.length} remotas)',
        tag: 'ObrasLocal',
      );
    } catch (e, st) {
      _logger.error(
        'Error guardando obras locales',
        error: e,
        stackTrace: st,
        tag: 'ObrasLocal',
      );
      throw StorageException('No se pudo guardar obras offline', cause: e);
    }
  }
}
