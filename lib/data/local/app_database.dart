import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/data/local/app_database_schema.dart';
import 'package:skala/data/local/app_database_user_schema.dart';
import 'package:skala/data/local/legacy_prefs_migrator.dart';

class AppDatabase {
  AppDatabase({AppLogger? logger}) : _logger = logger ?? AppLogger.instance;

  final AppLogger _logger;
  Database? _db;
  Future<Database>? _opening;

  // Fix: dos llamadas simultáneas en el arranque abrían la base dos veces;
  // ahora con la migración desde prefs eso la correría dos veces. Se comparte
  // un único Future de apertura (y se descarta si falla, para reintentar).
  Future<Database> get database => _opening ??= _openOnce();

  Future<Database> _openOnce() async {
    try {
      final db = await _open();
      _db = db;
      return db;
    } catch (_) {
      _opening = null;
      rethrow;
    }
  }

  Future<Database> _open() async {
    try {
      final dbPath = await getDatabasesPath();
      final path = p.join(dbPath, 'skala.db');
      _logger.info('Abriendo SQLite en $path', tag: 'AppDatabase');
      // Fix: await para que un fallo al abrir caiga en este catch.
      final db = await openDatabase(
        path,
        version: AppDatabaseSchema.version,
        onCreate: (db, version) async {
          await AppDatabaseSchema.createAll(db);
          _logger.info('Schema v$version creado', tag: 'AppDatabase');
        },
        // Fix: onUpgrade del openDatabase debe ejecutar la migración v1→v2.
        onUpgrade: onUpgrade,
      );
      // Fix: pasa a SQLite lo que quedó en prefs de versiones anteriores
      // (cola offline incluida) antes de que cualquier datasource lea.
      await LegacyPrefsMigrator(logger: _logger).migrate(db);
      return db;
    } catch (e, st) {
      _logger.error(
        'No se pudo abrir SQLite',
        error: e,
        stackTrace: st,
        tag: 'AppDatabase',
      );
      throw StorageException('No se pudo abrir la base local', cause: e);
    }
  }

  // Fix: logout debe borrar la cache de lectura (obras/remisiones/etiquetas);
  // antes quedaba intacta y el siguiente usuario del dispositivo la veía.
  Future<void> limpiarTodo() async {
    final db = await database;
    await db.transaction((txn) async {
      for (final tabla in AppDatabaseSchema.allTables) {
        await txn.delete(tabla);
      }
    });
    _logger.info('Cache local SQLite limpiada (logout)', tag: 'AppDatabase');
  }

  Future<void> close() async {
    final db = _db;
    if (db == null) return;
    await db.close();
    _db = null;
    _opening = null;
  }

  Future<void> onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Fix: v2 en dispositivo pudo crearse sin migrar columnas (onUpgrade era no-op).
    // v3 fuerza recrear tablas de detalle con schema actual (codigo_obra, etc.).
    // Fix: v4 op INTEGER → TEXT (orden_produccion String).
    if (oldVersion < 4) {
      await db.execute(
        'DROP TABLE IF EXISTS ${AppDatabaseSchema.tableRemisionLineas}',
      );
      await db.execute(
        'DROP TABLE IF EXISTS ${AppDatabaseSchema.tableRemisionEncabezado}',
      );
      await db.execute(AppDatabaseSchema.createRemisionEncabezado);
      await db.execute(AppDatabaseSchema.createRemisionLineas);
      _logger.info(
        'Tablas detalle remisión recreadas (v$oldVersion → v$newVersion)',
        tag: 'AppDatabase',
      );
    }
    // Fix: v5 agrega columnas de specs (porcentaje/alto/ancho/vidrio/color) a
    // remision_lineas —antes se leían del API y se descartaban al cachear— y
    // crea la tabla etiquetas (el GET de escaneo no tenía cache local).
    if (oldVersion < 5) {
      await db.execute(
        'DROP TABLE IF EXISTS ${AppDatabaseSchema.tableRemisionLineas}',
      );
      await db.execute(AppDatabaseSchema.createRemisionLineas);
      await db.execute(AppDatabaseSchema.createEtiquetas);
      _logger.info(
        'remision_lineas recreada + tabla etiquetas creada (v$oldVersion → v$newVersion)',
        tag: 'AppDatabase',
      );
    }
    // Fix: v6 agrega columna pieza a remision_lineas (distinta de cant_articulos).
    if (oldVersion < 6) {
      await db.execute(
        'DROP TABLE IF EXISTS ${AppDatabaseSchema.tableRemisionLineas}',
      );
      await db.execute(AppDatabaseSchema.createRemisionLineas);
      _logger.info(
        'remision_lineas recreada con columna pieza (v$oldVersion → v$newVersion)',
        tag: 'AppDatabase',
      );
    }
    // Fix: v7 crea remisiones_conductor (cache offline de "Mis remisiones").
    if (oldVersion < 7) {
      await db.execute(
        'DROP TABLE IF EXISTS ${AppDatabaseSchema.tableRemisionesConductor}',
      );
      await db.execute(AppDatabaseSchema.createRemisionesConductor);
      _logger.info(
        'Tabla remisiones_conductor creada (v$oldVersion → v$newVersion)',
        tag: 'AppDatabase',
      );
    }
    // Fix: v8 agrega nombre_obra a remisiones_conductor (tab GENERAL sin Obra real).
    if (oldVersion < 8) {
      await db.execute(
        'DROP TABLE IF EXISTS ${AppDatabaseSchema.tableRemisionesConductor}',
      );
      await db.execute(AppDatabaseSchema.createRemisionesConductor);
      _logger.info(
        'remisiones_conductor recreada con columna nombre_obra (v$oldVersion → v$newVersion)',
        tag: 'AppDatabase',
      );
    }
    // Fix: v9 agrega total_remisiones a obras; cache se rellena en el próximo sync.
    if (oldVersion < 9) {
      await db.execute(
        'ALTER TABLE ${AppDatabaseSchema.tableObras} '
        'ADD COLUMN total_remisiones INTEGER NOT NULL DEFAULT 0',
      );
      _logger.info(
        'obras con columna total_remisiones (v$oldVersion → v$newVersion)',
        tag: 'AppDatabase',
      );
    }
    // Fix: v10 agrega codigo_producto a remision_lineas (POST /recepcion
    // lo necesita; `op` es orden_produccion). Se llena en el próximo GET.
    if (oldVersion < 10 && oldVersion >= 6) {
      await db.execute(
        'ALTER TABLE ${AppDatabaseSchema.tableRemisionLineas} '
        "ADD COLUMN codigo_producto TEXT NOT NULL DEFAULT ''",
      );
      _logger.info(
        'remision_lineas con columna codigo_producto (v$oldVersion → v$newVersion)',
        tag: 'AppDatabase',
      );
    }
    // Fix: v11 crea las tablas de datos del usuario (antes en prefs).
    if (oldVersion < 11) {
      await AppDatabaseUserSchema.createAll(db);
      _logger.info(
        'Tablas de datos del usuario creadas (v$oldVersion → v$newVersion)',
        tag: 'AppDatabase',
      );
    }
    // Fix: v12 agrega pieces a noconformidades; si viene de <11 la tabla ya
    // se creó con la columna en createAll.
    if (oldVersion < 12 && oldVersion >= 11) {
      await db.execute(
        'ALTER TABLE ${AppDatabaseUserSchema.tableNoconformidades} '
        "ADD COLUMN pieces TEXT NOT NULL DEFAULT '[]'",
      );
      _logger.info(
        'noconformidades con columna pieces (v$oldVersion → v$newVersion)',
        tag: 'AppDatabase',
      );
    }
    // Fix: v13 agrega pasos_guardados a instalaciones (pasos que ya no se
    // pueden revertir); filas previas quedan NULL = todo lo completado se guardó.
    if (oldVersion < 13 && oldVersion >= 11) {
      await db.execute(
        'ALTER TABLE ${AppDatabaseUserSchema.tableInstalaciones} '
        'ADD COLUMN pasos_guardados TEXT',
      );
      _logger.info(
        'instalaciones con columna pasos_guardados (v$oldVersion → v$newVersion)',
        tag: 'AppDatabase',
      );
    }
    // Fix: v14 la cache de NC pasa de OP a remisión (query_key) y agrega
    // remisiones; es solo cache del backend, se recrea y se llena al consultar.
    if (oldVersion < 14 && oldVersion >= 11) {
      await db.execute(
        'DROP TABLE IF EXISTS ${AppDatabaseUserSchema.tableNovedadesInstalacion}',
      );
      await db.execute(AppDatabaseUserSchema.createNovedadesInstalacion);
      _logger.info(
        'novedades_instalacion recreada por remisión (v$oldVersion → v$newVersion)',
        tag: 'AppDatabase',
      );
    }
    // v15: caché de instalación por referencia (solo lectura del backend).
    if (oldVersion < 15) {
      await db.execute(AppDatabaseSchema.createInstalacionReferenciaCache);
      _logger.info(
        'Tabla instalacion_referencia_cache creada (v$oldVersion → v$newVersion)',
        tag: 'AppDatabase',
      );
    }
    _logger.info(
      'Upgrade SQLite $oldVersion → $newVersion',
      tag: 'AppDatabase',
    );
  }
}
