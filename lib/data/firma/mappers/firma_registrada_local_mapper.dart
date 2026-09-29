import 'package:skala/data/local/app_database_user_schema.dart';
import 'package:skala/domain/entities/firma_registrada.dart';
import 'package:skala/domain/entities/tipo_firma_remision.dart';

// Fix: mapeo SQLite ↔ FirmaRegistrada (una fila por remisión y tipo de firma).
abstract final class FirmaRegistradaLocalMapper {
  static String get table => AppDatabaseUserSchema.tableFirmasRegistradas;

  // Fix: misma normalización que la clave de prefs (trim + minúsculas).
  static String key(String codigoRemision) =>
      codigoRemision.trim().toLowerCase();

  static Map<String, Object?> toRow(FirmaRegistrada firma) => {
    'codigo_key': key(firma.codigoRemision),
    'tipo': firma.tipo.name,
    'codigo_remision': firma.codigoRemision,
    'firma_b64': firma.firmaB64,
    'fecha': firma.fecha.toIso8601String(),
    'synced_at': firma.syncedAt?.toIso8601String(),
  };

  // Fix: null si el tipo guardado ya no existe (mismo criterio que antes).
  static FirmaRegistrada? fromRow(Map<String, Object?> row) {
    final tipo = tipoFromName(row['tipo'] as String?);
    if (tipo == null) return null;
    final syncedRaw = row['synced_at'] as String?;
    return FirmaRegistrada(
      codigoRemision: (row['codigo_remision'] as String?) ?? '',
      tipo: tipo,
      firmaB64: (row['firma_b64'] as String?) ?? '',
      fecha:
          DateTime.tryParse((row['fecha'] as String?) ?? '') ?? DateTime.now(),
      syncedAt: syncedRaw != null ? DateTime.tryParse(syncedRaw) : null,
    );
  }

  // Fix: sin extensión byName para no depender de que el nombre exista.
  static TipoFirmaRemision? tipoFromName(String? name) {
    for (final tipo in TipoFirmaRemision.values) {
      if (tipo.name == name) return tipo;
    }
    return null;
  }
}
