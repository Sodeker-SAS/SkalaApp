import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/data/firma/mappers/firma_registrada_local_mapper.dart';
import 'package:skala/data/local/app_database_user_schema.dart';
import 'package:skala/data/local/legacy_prefs_reader.dart';
import 'package:skala/data/seguimiento/mappers/seguimiento_obra_mapper.dart';
import 'package:skala/data/sync/mappers/pending_sync_local_mapper.dart';
import 'package:skala/domain/entities/estado_noconformidad.dart';
import 'package:skala/domain/repositories/pending_sync_repository.dart';

// Fix: hasta v10 lo registrado por el usuario (y la cola offline) vivía en
// SharedPreferences. Al actualizar se copia una sola vez a SQLite, en una
// transacción; las claves viejas se borran solo si la copia terminó bien.
// Si falla, se loguea y se reintenta en la próxima apertura (no bloquea).
class LegacyPrefsMigrator {
  LegacyPrefsMigrator({AppLogger? logger})
    : _logger = logger ?? AppLogger.instance;

  static const _tag = 'LegacyPrefsMigrator';
  static const _doneFlag = 'legacy_prefs_migrated_to_sqlite_v11';

  final AppLogger _logger;

  Future<void> migrate(Database db) async {
    try {
      final sharedPrefs = await SharedPreferences.getInstance();
      if (sharedPrefs.getBool(_doneFlag) ?? false) return;

      final prefs = LegacyPrefsReader(sharedPrefs, logger: _logger);
      await db.transaction((txn) async {
        await _pending(txn, prefs);
        await _recepciones(txn, prefs);
        await _firmas(txn, prefs);
        await _publicaciones(txn, prefs);
        await _seguimientosObra(txn, prefs);
        await _noconformidades(txn, prefs);
        await _instalaciones(txn, prefs);
      });

      // Fix: la bandera va antes de borrar: si se corta aquí, las claves
      // sobrantes las limpia LocalUserDataCleaner en el logout.
      await sharedPrefs.setBool(_doneFlag, true);
      for (final key in prefs.migratedKeys) {
        await sharedPrefs.remove(key);
      }
      _logger.info(
        'Datos de prefs migrados a SQLite (${prefs.migratedKeys.length} claves)',
        tag: _tag,
      );
    } catch (e, st) {
      _logger.error(
        'No se pudieron migrar datos de prefs a SQLite; se reintenta luego',
        error: e,
        stackTrace: st,
        tag: _tag,
      );
    }
  }

  Future<void> _pending(Transaction txn, LegacyPrefsReader prefs) async {
    const key = 'pending_sync_queue_v1';
    for (final json in prefs.jsonList(key)) {
      final entry = PendingSyncEntry.fromJson(json);
      if (entry.id.isEmpty || entry.type.isEmpty) continue;
      await txn.insert(
        AppDatabaseUserSchema.tablePendingSync,
        PendingSyncLocalMapper.toRow(entry),
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
  }

  Future<void> _recepciones(Transaction txn, LegacyPrefsReader prefs) async {
    const prefix = 'recepcion_etiquetas_';
    for (final key in prefs.keysWithPrefix(prefix)) {
      final codigoKey = key.substring(prefix.length);
      // Fix: el leer() viejo devolvía null con valor vacío; no crear fila.
      if ((prefs.getString(key) ?? '').isEmpty) {
        prefs.markMigrated(key);
        continue;
      }
      final observacionKey = 'recepcion_observacion_$codigoKey';
      final syncedKey = 'recepcion_synced_at_$codigoKey';
      final etiquetas = prefs.jsonList(key);
      prefs.markAllMigrated([observacionKey, syncedKey]);
      if (await _exists(
        txn,
        AppDatabaseUserSchema.tableRecepciones,
        'codigo_key',
        codigoKey,
      )) {
        continue;
      }
      await txn.insert(AppDatabaseUserSchema.tableRecepciones, {
        'codigo_key': codigoKey,
        'codigo_remision': codigoKey,
        'observacion': prefs.getString(observacionKey) ?? '',
        'synced_at': prefs.getString(syncedKey),
      });
      for (final etiqueta in etiquetas) {
        await txn.insert(AppDatabaseUserSchema.tableRecepcionEtiquetas, {
          'codigo_key': codigoKey,
          'codigo_producto': (etiqueta['codigo_producto'] as String?) ?? '',
          'cantidad_recibida':
              (etiqueta['cantidad_recibida'] as num?)?.toInt() ?? 0,
        });
      }
    }
  }

  Future<void> _firmas(Transaction txn, LegacyPrefsReader prefs) async {
    for (final key in prefs.keysWithPrefix('firma_sync_')) {
      prefs.markMigrated(key);
      final decoded = prefs.decode(prefs.getString(key));
      if (decoded is! Map) continue;
      final tipo = FirmaRegistradaLocalMapper.tipoFromName(
        decoded['tipo'] as String?,
      );
      if (tipo == null) continue;
      final codigoRemision = (decoded['codigoRemision'] as String?) ?? '';
      await txn.insert(
        AppDatabaseUserSchema.tableFirmasRegistradas,
        {
          'codigo_key': FirmaRegistradaLocalMapper.key(codigoRemision),
          'tipo': tipo.name,
          'codigo_remision': codigoRemision,
          'firma_b64': (decoded['firmaB64'] as String?) ?? '',
          'fecha':
              (decoded['fechaIso'] as String?) ??
              DateTime.now().toIso8601String(),
          'synced_at': decoded['syncedAtIso'] as String?,
        },
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
  }

  // Fix: en prefs la más reciente iba primero; se inserta al revés para que
  // el orden seq DESC del datasource nuevo sea el mismo.
  Future<void> _publicaciones(Transaction txn, LegacyPrefsReader prefs) async {
    final items = prefs.jsonList('seguimiento_publicaciones');
    for (final json in items.reversed) {
      final id = (json['id'] as String?) ?? '';
      if (id.isEmpty) continue;
      await txn.insert(
        AppDatabaseUserSchema.tableSeguimientoPublicaciones,
        {
          'id': id,
          'texto': (json['texto'] as String?) ?? '',
          'codigos_remision': jsonEncode(json['codigosRemision'] ?? const []),
          'fecha':
              (json['fecha'] as String?) ?? DateTime.now().toIso8601String(),
          'rutas_imagen': jsonEncode(json['rutasImagen'] ?? const []),
          'synced_at': json['syncedAtIso'] as String?,
          'project_code': (json['projectCode'] as String?) ?? '',
          'remision_code': json['remisionCode'] as String?,
          'image_sources': jsonEncode(json['imageSources'] ?? const []),
        },
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
  }

  Future<void> _seguimientosObra(
    Transaction txn,
    LegacyPrefsReader prefs,
  ) async {
    const scopes = {
      'seguimientos_obra_': 'obra',
      'seguimientos_remision_': 'remision',
    };
    for (final MapEntry(key: prefix, value: scope) in scopes.entries) {
      for (final key in prefs.keysWithPrefix(prefix)) {
        final scopeCode = key.substring(prefix.length);
        final items = prefs.jsonList(key);
        await txn.delete(
          AppDatabaseUserSchema.tableSeguimientosObra,
          where: 'scope = ? AND scope_code = ?',
          whereArgs: [scope, scopeCode],
        );
        for (final json in items) {
          await txn.insert(AppDatabaseUserSchema.tableSeguimientosObra, {
            ...SeguimientoObraMapper.toJson(
              SeguimientoObraMapper.fromJson(json),
            ),
            'scope': scope,
            'scope_code': scopeCode,
          });
        }
      }
    }
  }

  Future<void> _noconformidades(
    Transaction txn,
    LegacyPrefsReader prefs,
  ) async {
    for (final json in prefs.jsonList('noconformidades_registradas')) {
      final op = (json['op'] as String?) ?? '';
      if (op.isEmpty) continue;
      await txn.insert(
        AppDatabaseUserSchema.tableNoconformidades,
        {
          'op': op,
          'id': (json['id'] as String?) ?? '',
          'referencia': (json['referencia'] as String?) ?? '',
          'descripcion': (json['descripcion'] as String?) ?? '',
          'detalle': (json['detalle'] as String?) ?? '',
          // Fix: mismo valor por defecto que el _fromJson viejo.
          'estado_code':
              (json['estadoCode'] as int?) ??
              EstadoNoconformidad.noResuelto.code,
          'articulos': (json['articulos'] as String?) ?? '',
          'observacion': (json['observacion'] as String?) ?? '',
          'imagen_paths': jsonEncode(json['imagenPaths'] ?? const []),
          'codigo_remision': (json['codigoRemision'] as String?) ?? '',
          'consecutivo_obra': (json['consecutivoObra'] as String?) ?? '',
          'production_order': (json['productionOrder'] as String?) ?? '',
          'piece': (json['piece'] as num?)?.toInt() ?? 1,
          'registered_at': json['registeredAt'] as String?,
        },
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
  }

  Future<void> _instalaciones(Transaction txn, LegacyPrefsReader prefs) async {
    const prefix = 'instalacion_porcentaje_';
    for (final key in prefs.keysWithPrefix(prefix)) {
      final obraKey = key.substring(prefix.length);
      final fechasKey = 'instalacion_fechas_$obraKey';
      final syncedKey = 'instalacion_synced_at_$obraKey';
      prefs.markAllMigrated([key, fechasKey, syncedKey]);
      final porcentaje = prefs.getDouble(key);
      if (porcentaje == null) continue;
      await txn.insert(
        AppDatabaseUserSchema.tableInstalaciones,
        {
          'obra_key': obraKey,
          'porcentaje': porcentaje,
          'fechas_pasos': prefs.getString(fechasKey) ?? '[]',
          'synced_at': prefs.getString(syncedKey),
        },
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
  }

  Future<bool> _exists(
    Transaction txn,
    String table,
    String column,
    String value,
  ) async {
    final rows = await txn.query(
      table,
      columns: [column],
      where: '$column = ?',
      whereArgs: [value],
      limit: 1,
    );
    return rows.isNotEmpty;
  }
}
