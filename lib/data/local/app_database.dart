import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/data/local/app_database_schema.dart';

class AppDatabase {
  AppDatabase({AppLogger? logger}) : _logger = logger ?? AppLogger.instance;

  final AppLogger _logger;
  Database? _db;

  Future<Database> get database async {
    final existing = _db;
    if (existing != null) return existing;
    _db = await _open();
    return _db!;
  }

  Future<Database> _open() async {
    try {
      final dbPath = await getDatabasesPath();
      final path = p.join(dbPath, 'skala.db');
      _logger.info('Abriendo SQLite en $path', tag: 'AppDatabase');
      return openDatabase(
        path,
        version: AppDatabaseSchema.version,
        onCreate: (db, version) async {
          await AppDatabaseSchema.createAll(db);
          _logger.info('Schema v$version creado', tag: 'AppDatabase');
        },
        // Fix: onUpgrade del openDatabase debe ejecutar la migración v1→v2.
        onUpgrade: onUpgrade,
      );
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

  Future<void> close() async {
    final db = _db;
    if (db == null) return;
    await db.close();
    _db = null;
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
    _logger.info(
      'Upgrade SQLite $oldVersion → $newVersion',
      tag: 'AppDatabase',
    );
  }
}
