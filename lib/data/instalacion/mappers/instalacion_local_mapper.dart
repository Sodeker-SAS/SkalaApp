import 'dart:convert';

import 'package:skala/data/local/app_database_user_schema.dart';
import 'package:skala/domain/entities/instalacion.dart';

// Fix: mapeo SQLite ↔ Instalacion; fechas de pasos como JSON de millis.
abstract final class InstalacionLocalMapper {
  static String get table => AppDatabaseUserSchema.tableInstalaciones;

  // Fix: misma normalización que la clave de prefs (trim + minúsculas).
  static String key(String obra) => obra.trim().toLowerCase();

  static String encodeFechas(List<DateTime?> fechas) =>
      jsonEncode(fechas.map((fecha) => fecha?.millisecondsSinceEpoch).toList());

  static List<DateTime?> decodeFechas(String? raw) {
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw);
    if (decoded is! List) return [];
    return decoded
        .map(
          (item) =>
              item is int ? DateTime.fromMillisecondsSinceEpoch(item) : null,
        )
        .toList();
  }

  static Instalacion fromRow(String obra, Map<String, Object?> row) {
    final syncedRaw = row['synced_at'] as String?;
    return Instalacion(
      obra: obra.trim(),
      porcentaje: (row['porcentaje'] as num?)?.toDouble() ?? 0,
      fechasPasos: decodeFechas(row['fechas_pasos'] as String?),
      syncedAt: syncedRaw != null ? DateTime.tryParse(syncedRaw) : null,
    );
  }
}
