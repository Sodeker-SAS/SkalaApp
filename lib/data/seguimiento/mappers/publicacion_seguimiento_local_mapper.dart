import 'dart:convert';

import 'package:skala/data/local/app_database_user_schema.dart';
import 'package:skala/domain/entities/seguimiento/publicacion_seguimiento.dart';
import 'package:skala/domain/entities/seguimiento/seguimiento_image_source.dart';

// Fix: mapeo SQLite ↔ PublicacionSeguimiento; listas como JSON en TEXT.
abstract final class PublicacionSeguimientoLocalMapper {
  static String get table =>
      AppDatabaseUserSchema.tableSeguimientoPublicaciones;

  static Map<String, Object?> toRow(PublicacionSeguimiento item) => {
    'id': item.id,
    'texto': item.texto,
    'codigos_remision': jsonEncode(item.codigosRemision),
    'fecha': item.fecha.toIso8601String(),
    'rutas_imagen': jsonEncode(item.rutasImagen),
    'synced_at': item.syncedAt?.toIso8601String(),
    'project_code': item.projectCode,
    'remision_code': item.remisionCode,
    'image_sources': jsonEncode(
      item.imageSources.map((source) => source.name).toList(),
    ),
  };

  static PublicacionSeguimiento fromRow(Map<String, Object?> row) {
    final syncedRaw = row['synced_at'] as String?;
    return PublicacionSeguimiento(
      id: (row['id'] as String?) ?? '',
      texto: (row['texto'] as String?) ?? '',
      codigosRemision: _stringList(row['codigos_remision']),
      fecha:
          DateTime.tryParse((row['fecha'] as String?) ?? '') ?? DateTime.now(),
      rutasImagen: _stringList(row['rutas_imagen']),
      syncedAt: syncedRaw != null ? DateTime.tryParse(syncedRaw) : null,
      projectCode: (row['project_code'] as String?) ?? '',
      remisionCode: row['remision_code'] as String?,
      imageSources: _jsonList(
        row['image_sources'],
      ).map((name) => SeguimientoImageSource.fromName('$name')).toList(),
    );
  }

  static List<String> _stringList(Object? raw) =>
      _jsonList(raw).whereType<String>().toList();

  static List<dynamic> _jsonList(Object? raw) {
    final decoded = jsonDecode((raw as String?) ?? '[]');
    return decoded is List ? decoded : const [];
  }
}
