import 'package:skala/data/local/app_database_schema.dart';
import 'package:skala/domain/entities/etiqueta.dart';

// Fix: mapeo SQLite ↔ Etiqueta en data/; dominio sin columnas SQL.
abstract final class EtiquetaLocalMapper {
  static String get table => AppDatabaseSchema.tableEtiquetas;

  static Map<String, Object?> toRow(
    Etiqueta etiqueta, {
    required String syncedAt,
  }) {
    return {
      'codigo_producto': etiqueta.codigoProducto,
      'pieza': etiqueta.pieza,
      'orden_produccion': etiqueta.ordenProduccion,
      'tipo_etiqueta': etiqueta.tipoEtiqueta,
      'cantidad': etiqueta.cantidad,
      'porcentaje_instalacion': etiqueta.porcentajeInstalacion,
      'consecutivo_etiqueta': etiqueta.consecutivoEtiqueta,
      'consecutivo_etiqueta_total': etiqueta.consecutivoEtiquetaTotal,
      'estado': etiqueta.estado,
      'consecutivo_radicado': etiqueta.consecutivoRadicado,
      'nombre_obra': etiqueta.nombreObra,
      'consecutivo_remision': etiqueta.consecutivoRemision,
      'cantidad_recibida': etiqueta.cantidadRecibida,
      'faltante': etiqueta.faltante,
      'fecha_recepcion': etiqueta.fechaRecepcion?.toIso8601String(),
      'synced_at': syncedAt,
    };
  }

  static Etiqueta fromRow(Map<String, Object?> row) {
    final fechaRaw = row['fecha_recepcion'] as String?;
    return Etiqueta(
      codigoProducto: (row['codigo_producto'] as String?) ?? '',
      pieza: (row['pieza'] as int?) ?? 1,
      ordenProduccion: (row['orden_produccion'] as String?) ?? '',
      tipoEtiqueta: (row['tipo_etiqueta'] as String?) ?? '',
      cantidad: (row['cantidad'] as int?) ?? 1,
      porcentajeInstalacion:
          (row['porcentaje_instalacion'] as num?)?.toDouble() ?? 0,
      consecutivoEtiqueta: (row['consecutivo_etiqueta'] as int?) ?? 1,
      consecutivoEtiquetaTotal:
          (row['consecutivo_etiqueta_total'] as int?) ?? 1,
      estado: (row['estado'] as int?) ?? 0,
      consecutivoRadicado: (row['consecutivo_radicado'] as String?) ?? '',
      nombreObra: (row['nombre_obra'] as String?) ?? '',
      consecutivoRemision: (row['consecutivo_remision'] as String?) ?? '',
      cantidadRecibida: row['cantidad_recibida'] as int?,
      faltante: row['faltante'] as int?,
      fechaRecepcion: fechaRaw != null ? DateTime.tryParse(fechaRaw) : null,
    );
  }
}
