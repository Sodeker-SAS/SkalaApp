// Fix: schema SQLite separado del open; un archivo = una responsabilidad (≤300 líneas).
abstract final class AppDatabaseSchema {
  static const int version = 3;

  static const String tableObras = 'obras';
  static const String tableRemisiones = 'remisiones';
  static const String tableRemisionEncabezado = 'remision_encabezado';
  static const String tableRemisionLineas = 'remision_lineas';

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
  op INTEGER NOT NULL DEFAULT 0,
  descripcion TEXT NOT NULL DEFAULT '',
  cantidad INTEGER NOT NULL DEFAULT 0,
  cant_articulos INTEGER NOT NULL DEFAULT 0,
  articulos TEXT NOT NULL DEFAULT '',
  synced_at TEXT NOT NULL
)
''';

  static Future<void> createAll(dynamic db) async {
    await db.execute(createObras);
    await db.execute(createRemisiones);
    await db.execute(createRemisionEncabezado);
    await db.execute(createRemisionLineas);
  }
}
