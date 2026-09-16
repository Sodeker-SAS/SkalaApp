import 'package:skala/data/local/app_database_schema.dart';
import 'package:skala/domain/entities/remision.dart';

// Fix: mapeo SQLite ↔ Remision para cache por conductor (tabla separada de la de por-obra).
abstract final class RemisionConductorLocalMapper {
  static String get table => AppDatabaseSchema.tableRemisionesConductor;

  static Map<String, Object?> toRow(
    Remision remision, {
    required String identificacionConductor,
    required String syncedAt,
  }) {
    return {
      'consecutivo': remision.codigoRemision,
      'identificacion_conductor': identificacionConductor,
      'fecha': remision.fechaRemision.toIso8601String(),
      'estado': remision.estadoRemision.toString(),
      'nombre_obra': remision.nombreObra,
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
      nombreObra: (row['nombre_obra'] as String?) ?? '',
    );
  }
}
