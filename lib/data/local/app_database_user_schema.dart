// Fix: v11 — lo que registra el usuario (y la cola offline) vivía en
// SharedPreferences como JSON en una sola clave; ahora son tablas SQLite.
// Separado de app_database_schema.dart (cache del backend) para no pasar de
// 300 líneas y no mezclar datos del usuario con cache de lectura.
abstract final class AppDatabaseUserSchema {
  static const String tablePendingSync = 'pending_sync';
  static const String tableRecepciones = 'recepciones';
  static const String tableRecepcionEtiquetas = 'recepcion_etiquetas';
  static const String tableFirmasRegistradas = 'firmas_registradas';
  static const String tableSeguimientoPublicaciones =
      'seguimiento_publicaciones';
  static const String tableSeguimientosObra = 'seguimientos_obra';
  static const String tableNoconformidades = 'noconformidades';
  static const String tableInstalaciones = 'instalaciones';
  static const String tableNovedadesInstalacion = 'novedades_instalacion';

  // Fix: seq conserva el orden FIFO que tenía la lista JSON de prefs.
  static const String createPendingSync =
      '''
CREATE TABLE IF NOT EXISTS $tablePendingSync (
  seq INTEGER PRIMARY KEY AUTOINCREMENT,
  id TEXT NOT NULL UNIQUE,
  type TEXT NOT NULL,
  payload_json TEXT NOT NULL,
  created_at TEXT NOT NULL
)
''';

  // Fix: codigo_key = código de remisión en minúsculas (misma clave que prefs).
  static const String createRecepciones =
      '''
CREATE TABLE IF NOT EXISTS $tableRecepciones (
  codigo_key TEXT PRIMARY KEY NOT NULL,
  codigo_remision TEXT NOT NULL,
  observacion TEXT NOT NULL DEFAULT '',
  synced_at TEXT
)
''';

  static const String createRecepcionEtiquetas =
      '''
CREATE TABLE IF NOT EXISTS $tableRecepcionEtiquetas (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  codigo_key TEXT NOT NULL,
  codigo_producto TEXT NOT NULL,
  cantidad_recibida INTEGER NOT NULL DEFAULT 0
)
''';

  static const String createFirmasRegistradas =
      '''
CREATE TABLE IF NOT EXISTS $tableFirmasRegistradas (
  codigo_key TEXT NOT NULL,
  tipo TEXT NOT NULL,
  codigo_remision TEXT NOT NULL,
  firma_b64 TEXT NOT NULL,
  fecha TEXT NOT NULL,
  synced_at TEXT,
  PRIMARY KEY (codigo_key, tipo)
)
''';

  // Fix: listas (remisiones, rutas, orígenes de foto) como JSON en TEXT.
  static const String createSeguimientoPublicaciones =
      '''
CREATE TABLE IF NOT EXISTS $tableSeguimientoPublicaciones (
  seq INTEGER PRIMARY KEY AUTOINCREMENT,
  id TEXT NOT NULL UNIQUE,
  texto TEXT NOT NULL DEFAULT '',
  codigos_remision TEXT NOT NULL DEFAULT '[]',
  fecha TEXT NOT NULL,
  rutas_imagen TEXT NOT NULL DEFAULT '[]',
  synced_at TEXT,
  project_code TEXT NOT NULL DEFAULT '',
  remision_code TEXT,
  image_sources TEXT NOT NULL DEFAULT '[]'
)
''';

  // Fix: cache del GET de seguimientos; scope = 'obra' | 'remision'. Columnas
  // con las claves del API para reutilizar SeguimientoObraMapper.
  static const String createSeguimientosObra =
      '''
CREATE TABLE IF NOT EXISTS $tableSeguimientosObra (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  scope TEXT NOT NULL,
  scope_code TEXT NOT NULL,
  codigo INTEGER NOT NULL DEFAULT 0,
  descripcion TEXT NOT NULL DEFAULT '',
  fecha_crea TEXT,
  nombre_usuario_crea TEXT NOT NULL DEFAULT '',
  nombre_tipo_seguimiento TEXT NOT NULL DEFAULT '',
  cantidad_adjuntos INTEGER NOT NULL DEFAULT 0,
  codigo_remision TEXT
)
''';

  // Fix: seq conserva el orden de registro (antes: append a la lista JSON).
  static const String createNoconformidades =
      '''
CREATE TABLE IF NOT EXISTS $tableNoconformidades (
  seq INTEGER PRIMARY KEY AUTOINCREMENT,
  op TEXT NOT NULL UNIQUE,
  id TEXT NOT NULL DEFAULT '',
  referencia TEXT NOT NULL DEFAULT '',
  descripcion TEXT NOT NULL DEFAULT '',
  detalle TEXT NOT NULL DEFAULT '',
  estado_code INTEGER NOT NULL,
  articulos TEXT NOT NULL DEFAULT '',
  observacion TEXT NOT NULL DEFAULT '',
  imagen_paths TEXT NOT NULL DEFAULT '[]',
  synced_at TEXT,
  codigo_remision TEXT NOT NULL DEFAULT '',
  consecutivo_obra TEXT NOT NULL DEFAULT '',
  production_order TEXT NOT NULL DEFAULT '',
  piece INTEGER NOT NULL DEFAULT 1,
  registered_at TEXT,
  pieces TEXT NOT NULL DEFAULT '[]'
)
''';

  // Fix: obra_key = obra en minúsculas; fechas_pasos = JSON de millis (o null).
  static const String createInstalaciones =
      '''
CREATE TABLE IF NOT EXISTS $tableInstalaciones (
  obra_key TEXT PRIMARY KEY NOT NULL,
  porcentaje REAL NOT NULL,
  fechas_pasos TEXT NOT NULL DEFAULT '[]',
  synced_at TEXT,
  pasos_guardados TEXT
)
''';

  // Fix: cache del GET /novedades/instalacion por orden de producción
  // (antes no se guardaba y sin red la lista quedaba vacía).
  static const String createNovedadesInstalacion =
      '''
CREATE TABLE IF NOT EXISTS $tableNovedadesInstalacion (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  query_key TEXT NOT NULL,
  codigo INTEGER NOT NULL DEFAULT 0,
  orden_produccion TEXT NOT NULL DEFAULT '',
  descripcion TEXT NOT NULL DEFAULT '',
  estado INTEGER NOT NULL DEFAULT 0,
  nombre_estado TEXT NOT NULL DEFAULT '',
  nombre_usuario_crea TEXT NOT NULL DEFAULT '',
  cantidad_adjuntos INTEGER NOT NULL DEFAULT 0,
  fecha TEXT,
  remisiones TEXT NOT NULL DEFAULT '[]'
)
''';

  static const List<String> allTables = [
    tablePendingSync,
    tableRecepciones,
    tableRecepcionEtiquetas,
    tableFirmasRegistradas,
    tableSeguimientoPublicaciones,
    tableSeguimientosObra,
    tableNoconformidades,
    tableInstalaciones,
    tableNovedadesInstalacion,
  ];

  static Future<void> createAll(dynamic db) async {
    await db.execute(createPendingSync);
    await db.execute(createRecepciones);
    await db.execute(createRecepcionEtiquetas);
    await db.execute(createFirmasRegistradas);
    await db.execute(createSeguimientoPublicaciones);
    await db.execute(createSeguimientosObra);
    await db.execute(createNoconformidades);
    await db.execute(createInstalaciones);
    await db.execute(createNovedadesInstalacion);
  }
}
