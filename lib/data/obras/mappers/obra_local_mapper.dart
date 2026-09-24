import 'package:skala/data/local/app_database_schema.dart';
import 'package:skala/domain/entities/obra.dart';

// Fix: mapeo SQLite ↔ Obra en data/; dominio no conoce columnas SQL.
abstract final class ObraLocalMapper {
  static String get table => AppDatabaseSchema.tableObras;

  /// Fix: PK única; index evita UNIQUE al repetir nombre+fecha sin consecutivo API.
  static String cacheKey(Obra obra, {required int index}) {
    final ref = obra.referencia.trim();
    if (ref.isNotEmpty) return ref;
    return 'local_${index}_'
        '${obra.nombreobra.hashCode}_'
        '${obra.direccion.hashCode}_'
        '${obra.fechaCreacion.millisecondsSinceEpoch}';
  }

  static Map<String, Object?> toRow(
    Obra obra, {
    required String syncedAt,
    required String cacheKey,
  }) {
    return {
      'consecutivo': cacheKey,
      'nombre': obra.nombreobra,
      'direccion': obra.direccion,
      // Fix: antes se dejaba vacía (ciudad solo vivía embebida en direccion);
      // ahora Obra.ciudad la trae aparte y sí se persiste.
      'ciudad': obra.ciudad,
      'fecha': obra.fechaCreacion.toIso8601String(),
      'estado': obra.estado,
      'total_remisiones': obra.totalRemisiones,
      'synced_at': syncedAt,
    };
  }

  static Obra fromRow(Map<String, Object?> row) {
    final fechaRaw = (row['fecha'] as String?) ?? '';
    final fecha =
        DateTime.tryParse(fechaRaw) ?? DateTime.fromMillisecondsSinceEpoch(0);
    final consecutivo = (row['consecutivo'] as String?) ?? '';
    // Fix: local_* no es consecutivo API; referencia vacía (remisiones necesitan API id).
    final referencia = consecutivo.startsWith('local_') ? '' : consecutivo;

    return Obra(
      nombreobra: (row['nombre'] as String?) ?? '',
      direccion: (row['direccion'] as String?) ?? '',
      referencia: referencia,
      fechaCreacion: fecha,
      estado: (row['estado'] as String?) ?? '',
      ciudad: (row['ciudad'] as String?) ?? '',
      totalRemisiones: (row['total_remisiones'] as int?) ?? 0,
    );
  }
}
