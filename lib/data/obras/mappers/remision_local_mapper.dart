import 'package:skala/data/local/app_database_schema.dart';
import 'package:skala/domain/entities/remision.dart';

// Fix: mapeo SQLite ↔ Remision en data/; dominio sin columnas SQL.
abstract final class RemisionLocalMapper {
  static String get table => AppDatabaseSchema.tableRemisiones;

  static Map<String, Object?> toRow(
    Remision remision, {
    required String consecutivoObra,
    required String syncedAt,
  }) {
    return {
      'consecutivo': remision.codigoRemision,
      'consecutivo_obra': consecutivoObra,
      'fecha': remision.fechaRemision.toIso8601String(),
      'estado': remision.estadoRemision.toString(),
      'synced_at': syncedAt,
    };
  }

  static Remision fromRow(Map<String, Object?> row) {
    final fechaRaw = (row['fecha'] as String?) ?? '';
    final fecha =
        DateTime.tryParse(fechaRaw) ?? DateTime.fromMillisecondsSinceEpoch(0);
    final estado = int.tryParse((row['estado'] as String?) ?? '') ?? 0;

    return Remision(
      codigoRemision: (row['consecutivo'] as String?) ?? '',
      fechaRemision: fecha,
      estadoRemision: estado,
    );
  }
}
