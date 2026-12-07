import 'package:skala/core/error/app_exception.dart';
import 'package:skala/data/instalacion/mappers/instalacion_local_mapper.dart';
import 'package:skala/data/local/app_database.dart';
import 'package:skala/domain/entities/instalacion.dart';

// Fix: porcentaje y fechas de instalación en SQLite (antes claves de prefs).
class InstalacionLocalDatasource {
  InstalacionLocalDatasource(this._db);

  final AppDatabase _db;

  // Fix: guardar no toca synced_at (en prefs era una clave aparte).
  Future<void> guardar(Instalacion instalacion) async {
    try {
      final database = await _db.database;
      final obraKey = InstalacionLocalMapper.key(instalacion.obra);
      // Fix: persistir fecha/hora de cada paso registrado para mostrarla al reabrir.
      final values = {
        'porcentaje': instalacion.porcentaje,
        'fechas_pasos': InstalacionLocalMapper.encodeFechas(
          instalacion.fechasPasos,
        ),
        // Fix: un cambio local queda sin sincronizar hasta que "Guardar" lo
        // envíe (la purga de 7 días no debe borrar % sin enviar).
        'synced_at': null,
        'pasos_guardados': InstalacionLocalMapper.encodePasos(
          instalacion.pasosGuardados,
        ),
      };
      await database.transaction((txn) async {
        final updated = await txn.update(
          InstalacionLocalMapper.table,
          values,
          where: 'obra_key = ?',
          whereArgs: [obraKey],
        );
        if (updated == 0) {
          await txn.insert(InstalacionLocalMapper.table, {
            'obra_key': obraKey,
            ...values,
          });
        }
      });
    } catch (e) {
      throw StorageException('No se pudo guardar la instalación', cause: e);
    }
  }

  Future<Instalacion?> leer(String obra) async {
    try {
      final database = await _db.database;
      final rows = await database.query(
        InstalacionLocalMapper.table,
        where: 'obra_key = ?',
        whereArgs: [InstalacionLocalMapper.key(obra)],
        limit: 1,
      );
      if (rows.isEmpty) return null;
      return InstalacionLocalMapper.fromRow(obra, rows.first);
    } catch (e) {
      throw StorageException('No se pudo leer la instalación', cause: e);
    }
  }

  /// Fix: marca cuándo el API confirmó este porcentaje (envío directo o flush).
  Future<void> marcarSincronizado(String obra) async {
    try {
      final database = await _db.database;
      await database.update(
        InstalacionLocalMapper.table,
        {'synced_at': DateTime.now().toIso8601String()},
        where: 'obra_key = ?',
        whereArgs: [InstalacionLocalMapper.key(obra)],
      );
    } catch (e) {
      throw StorageException(
        'No se pudo marcar la instalación como sincronizada',
        cause: e,
      );
    }
  }

  /// Fix: devuelve la clave normalizada (minúsculas), igual que el prefijo de prefs.
  Future<List<String>> listarObrasGuardadas() async {
    try {
      final database = await _db.database;
      final rows = await database.query(
        InstalacionLocalMapper.table,
        columns: ['obra_key'],
      );
      return rows.map((row) => (row['obra_key'] as String?) ?? '').toList();
    } catch (e) {
      throw StorageException(
        'No se pudo listar instalaciones guardadas',
        cause: e,
      );
    }
  }

  Future<void> eliminar(String obra) async {
    try {
      final database = await _db.database;
      await database.delete(
        InstalacionLocalMapper.table,
        where: 'obra_key = ?',
        whereArgs: [InstalacionLocalMapper.key(obra)],
      );
    } catch (e) {
      throw StorageException('No se pudo eliminar la instalación', cause: e);
    }
  }
}
