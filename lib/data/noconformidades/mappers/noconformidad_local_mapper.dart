import 'dart:convert';

import 'package:skala/data/local/app_database_user_schema.dart';
import 'package:skala/domain/entities/estado_noconformidad.dart';
import 'package:skala/domain/entities/noconformidad/noconformidad.dart';

// Fix: mapeo SQLite ↔ Noconformidad; rutas de fotos como JSON en TEXT.
abstract final class NoconformidadLocalMapper {
  static String get table => AppDatabaseUserSchema.tableNoconformidades;

  // Fix: synced_at ahora se persiste; en prefs el JSON no lo incluía y la NC
  // quedaba "pendiente" para siempre aunque el backend ya la tuviera.
  static Map<String, Object?> toRow(Noconformidad item) => {
    'op': item.op,
    'id': item.id,
    'referencia': item.referencia,
    'descripcion': item.descripcion,
    'detalle': item.detalle,
    'estado_code': item.estado.code,
    'articulos': item.articulos,
    'observacion': item.observacion,
    'imagen_paths': jsonEncode(item.imagenPaths),
    'synced_at': item.syncedAt?.toIso8601String(),
    'codigo_remision': item.codigoRemision,
    'consecutivo_obra': item.consecutivoObra,
    'production_order': item.productionOrder,
    'piece': item.piece,
    'pieces': jsonEncode(item.pieces),
    'registered_at': item.registeredAt?.toIso8601String(),
  };

  static Noconformidad fromRow(Map<String, Object?> row) {
    final decodedPaths = jsonDecode((row['imagen_paths'] as String?) ?? '[]');
    final decodedPieces = jsonDecode((row['pieces'] as String?) ?? '[]');
    return Noconformidad(
      id: (row['id'] as String?) ?? '',
      referencia: (row['referencia'] as String?) ?? '',
      descripcion: (row['descripcion'] as String?) ?? '',
      detalle: (row['detalle'] as String?) ?? '',
      estado: EstadoNoconformidad.fromCode(
        (row['estado_code'] as int?) ?? EstadoNoconformidad.noResuelto.code,
      ),
      op: (row['op'] as String?) ?? '',
      articulos: (row['articulos'] as String?) ?? '',
      observacion: (row['observacion'] as String?) ?? '',
      imagenPaths: decodedPaths is List
          ? decodedPaths.whereType<String>().toList()
          : const [],
      syncedAt: DateTime.tryParse((row['synced_at'] as String?) ?? ''),
      codigoRemision: (row['codigo_remision'] as String?) ?? '',
      consecutivoObra: (row['consecutivo_obra'] as String?) ?? '',
      productionOrder: (row['production_order'] as String?) ?? '',
      piece: (row['piece'] as num?)?.toInt() ?? 1,
      pieces: decodedPieces is List
          ? decodedPieces.whereType<num>().map((p) => p.toInt()).toList()
          : const [],
      registeredAt: DateTime.tryParse((row['registered_at'] as String?) ?? ''),
    );
  }
}
