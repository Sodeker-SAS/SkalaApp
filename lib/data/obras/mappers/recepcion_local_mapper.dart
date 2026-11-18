import 'package:skala/data/local/app_database_user_schema.dart';
import 'package:skala/domain/entities/etiqueta_recepcion.dart';
import 'package:skala/domain/entities/recepcion_registrada.dart';

// Fix: mapeo SQLite ↔ RecepcionRegistrada (cabecera + cantidades por etiqueta).
abstract final class RecepcionLocalMapper {
  static String get table => AppDatabaseUserSchema.tableRecepciones;
  static String get etiquetasTable =>
      AppDatabaseUserSchema.tableRecepcionEtiquetas;

  // Fix: misma normalización que la clave de prefs (trim + minúsculas).
  static String key(String codigoRemision) =>
      codigoRemision.trim().toLowerCase();

  static Map<String, Object?> etiquetaToRow(
    String codigoKey,
    EtiquetaRecepcion etiqueta,
  ) => {
    'codigo_key': codigoKey,
    'codigo_producto': etiqueta.codigoProducto,
    'cantidad_recibida': etiqueta.cantidadRecibida,
  };

  static EtiquetaRecepcion etiquetaFromRow(Map<String, Object?> row) =>
      EtiquetaRecepcion(
        codigoProducto: (row['codigo_producto'] as String?) ?? '',
        cantidadRecibida: (row['cantidad_recibida'] as num?)?.toInt() ?? 0,
      );

  static RecepcionRegistrada fromRows(
    String codigoRemision,
    Map<String, Object?> header,
    List<Map<String, Object?>> etiquetaRows,
  ) {
    final syncedRaw = header['synced_at'] as String?;
    return RecepcionRegistrada(
      codigoRemision: codigoRemision.trim(),
      etiquetas: etiquetaRows.map(etiquetaFromRow).toList(),
      observacion: (header['observacion'] as String?) ?? '',
      syncedAt: syncedRaw != null ? DateTime.tryParse(syncedRaw) : null,
    );
  }
}
