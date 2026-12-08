import 'package:skala/data/local/app_database_user_schema.dart';

// Fix: schema SQLite separado del open; un archivo = una responsabilidad (≤300 líneas).
abstract final class AppDatabaseSchema {
  // Fix: v5 agrega columnas de specs a remision_lineas y tabla etiquetas
  // (antes se descartaban/no se cacheaban campos que sí llegan del API).
  // Fix: v6 agrega columna pieza a remision_lineas (distinta de cant_articulos).
  // Fix: v7 agrega tabla remisiones_conductor (cache offline del listado "Mis remisiones").
  // Fix: v8 agrega columna nombre_obra a remisiones_conductor (tab GENERAL sin Obra real).
  // Fix: v9 agrega columna total_remisiones a obras (filtro offline del listado).
  // Fix: v11 agrega las tablas de datos del usuario (AppDatabaseUserSchema).
  // Fix: v12 agrega columna pieces a noconformidades (NC desde recepción).
  // Fix: v14 cache de NC por remisión (query_key) + columna remisiones.
  // v15 agrega la caché de instalación por referencia.
  static const int version = 15;

  static const String tableObras = 'obras';
  static const String tableRemisiones = 'remisiones';
  static const String tableRemisionesConductor = 'remisiones_conductor';
  static const String tableRemisionEncabezado = 'remision_encabezado';
  static const String tableRemisionLineas = 'remision_lineas';
  static const String tableEtiquetas = 'etiquetas';
  static const String tableInstalacionReferenciaCache =
      'instalacion_referencia_cache';

  /// Fix: CREATE en v1; migraciones futuras van en onUpgrade, no aquí mezclado con UI.
  static const String createObras =
      '''
CREATE TABLE IF NOT EXISTS $tableObras (
  consecutivo TEXT PRIMARY KEY NOT NULL,
  nombre TEXT NOT NULL,
  direccion TEXT NOT NULL,
  ciudad TEXT NOT NULL,
  fecha TEXT NOT NULL,
  estado TEXT NOT NULL,
  total_remisiones INTEGER NOT NULL DEFAULT 0,
  synced_at TEXT NOT NULL
)
''';

  static const String createRemisiones =
      '''
CREATE TABLE IF NOT EXISTS $tableRemisiones (
  consecutivo TEXT PRIMARY KEY NOT NULL,
  consecutivo_obra TEXT NOT NULL,
  fecha TEXT NOT NULL,
  estado TEXT NOT NULL,
  synced_at TEXT NOT NULL
)
''';

  static const String createRemisionEncabezado =
      '''
CREATE TABLE IF NOT EXISTS $tableRemisionEncabezado (
  consecutivo TEXT PRIMARY KEY NOT NULL,
  codigo_obra INTEGER NOT NULL DEFAULT 0,
  ciudad TEXT NOT NULL DEFAULT '',
  direccion TEXT NOT NULL DEFAULT '',
  conductor TEXT NOT NULL DEFAULT '',
  transportadora TEXT NOT NULL DEFAULT '',
  placa TEXT NOT NULL DEFAULT '',
  sello_seguridad TEXT NOT NULL DEFAULT '',
  valor REAL NOT NULL DEFAULT 0,
  observacion TEXT NOT NULL DEFAULT '',
  synced_at TEXT NOT NULL
)
''';

  static const String createRemisionLineas =
      '''
CREATE TABLE IF NOT EXISTS $tableRemisionLineas (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  consecutivo_remision TEXT NOT NULL,
  op TEXT NOT NULL DEFAULT '',
  descripcion TEXT NOT NULL DEFAULT '',
  cantidad INTEGER NOT NULL DEFAULT 0,
  cant_articulos INTEGER NOT NULL DEFAULT 0,
  pieza INTEGER NOT NULL DEFAULT 1,
  articulos TEXT NOT NULL DEFAULT '',
  porcentaje_instalacion REAL NOT NULL DEFAULT 0,
  alto REAL,
  ancho REAL,
  vidrio TEXT,
  color TEXT,
  codigo_producto TEXT NOT NULL DEFAULT '',
  synced_at TEXT NOT NULL
)
''';

  /// Fix: cache de GET /remisiones?identificacion_conductor=; separada de
  /// $tableRemisiones (esa es por obra) porque agrupa remisiones de varias obras.
  static const String createRemisionesConductor =
      '''
CREATE TABLE IF NOT EXISTS $tableRemisionesConductor (
  consecutivo TEXT PRIMARY KEY NOT NULL,
  identificacion_conductor TEXT NOT NULL,
  fecha TEXT NOT NULL,
  estado TEXT NOT NULL,
  nombre_obra TEXT NOT NULL DEFAULT '',
  synced_at TEXT NOT NULL
)
''';

  /// Fix: cache de GET /etiqueta/{codigo}; hoy ese endpoint no tenía tabla propia.
  static const String createEtiquetas =
      '''
CREATE TABLE IF NOT EXISTS $tableEtiquetas (
  codigo_producto TEXT PRIMARY KEY NOT NULL,
  pieza INTEGER NOT NULL DEFAULT 1,
  orden_produccion TEXT NOT NULL DEFAULT '',
  tipo_etiqueta TEXT NOT NULL DEFAULT '',
  cantidad INTEGER NOT NULL DEFAULT 1,
  porcentaje_instalacion REAL NOT NULL DEFAULT 0,
  consecutivo_etiqueta INTEGER NOT NULL DEFAULT 1,
  consecutivo_etiqueta_total INTEGER NOT NULL DEFAULT 1,
  estado INTEGER NOT NULL DEFAULT 0,
  consecutivo_radicado TEXT NOT NULL DEFAULT '',
  nombre_obra TEXT NOT NULL DEFAULT '',
  consecutivo_remision TEXT NOT NULL DEFAULT '',
  cantidad_recibida INTEGER,
  faltante INTEGER,
  fecha_recepcion TEXT,
  synced_at TEXT NOT NULL
)
''';

  /// Caché de instalación por referencia: el `data` del API como JSON por
  /// consulta (referencias de una obra, unidades de una referencia).
  static const String createInstalacionReferenciaCache =
      '''
CREATE TABLE IF NOT EXISTS $tableInstalacionReferenciaCache (
  query_key TEXT PRIMARY KEY NOT NULL,
  payload_json TEXT NOT NULL,
  synced_at TEXT NOT NULL
)
''';

  // Fix: logout limpia todas las tablas de cache; lista única evita repetir
  // los nombres en app_database.dart y desincronizarse si se agrega una tabla.
  static const List<String> allTables = [
    tableObras,
    tableRemisiones,
    tableRemisionesConductor,
    tableRemisionEncabezado,
    tableRemisionLineas,
    tableEtiquetas,
    tableInstalacionReferenciaCache,
    // Fix: logout también limpia datos del usuario (antes LocalUserDataCleaner
    // sobre prefs); solo se llama con la cola de pendientes vacía.
    ...AppDatabaseUserSchema.allTables,
  ];

  static Future<void> createAll(dynamic db) async {
    await db.execute(createObras);
    await db.execute(createRemisiones);
    await db.execute(createRemisionesConductor);
    await db.execute(createRemisionEncabezado);
    await db.execute(createRemisionLineas);
    await db.execute(createEtiquetas);
    await db.execute(createInstalacionReferenciaCache);
    await AppDatabaseUserSchema.createAll(db);
  }
}
