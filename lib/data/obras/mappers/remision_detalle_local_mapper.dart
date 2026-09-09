import 'package:skala/data/local/app_database_schema.dart';
import 'package:skala/data/obras/mappers/remision_detalle_mapper.dart';
import 'package:skala/domian/entities/detalles_remision/detalles_remision_detalles.dart';
import 'package:skala/domian/entities/detalles_remision/detalles_remision_general.dart';

// Fix: SQLite ↔ RemisionDetalleMapped; sin HTTP ni UI.
abstract final class RemisionDetalleLocalMapper {
  static String get tableEncabezado =>
      AppDatabaseSchema.tableRemisionEncabezado;
  static String get tableLineas => AppDatabaseSchema.tableRemisionLineas;

  static Map<String, Object?> encabezadoToRow(
    String consecutivo,
    DetalleRemisionGeneral g, {
    required String syncedAt,
  }) {
    return {
      'consecutivo': consecutivo,
      'codigo_obra': g.codigoObra,
      'ciudad': g.ciudad,
      'direccion': g.direccion,
      'conductor': g.conductor,
      'transportadora': g.transportadora,
      'placa': g.placa,
      'sello_seguridad': g.selloSeguridad,
      'valor': g.valor,
      'observacion': g.observacion,
      'synced_at': syncedAt,
    };
  }

  static DetalleRemisionGeneral encabezadoFromRow(Map<String, Object?> row) {
    return DetalleRemisionGeneral(
      codigoObra: (row['codigo_obra'] as int?) ?? 0,
      ciudad: (row['ciudad'] as String?) ?? '',
      direccion: (row['direccion'] as String?) ?? '',
      conductor: (row['conductor'] as String?) ?? '',
      transportadora: (row['transportadora'] as String?) ?? '',
      placa: (row['placa'] as String?) ?? '',
      selloSeguridad: (row['sello_seguridad'] as String?) ?? '',
      valor: (row['valor'] as num?)?.toDouble() ?? 0,
      observacion: (row['observacion'] as String?) ?? '',
    );
  }

  static Map<String, Object?> lineaToRow(
    String consecutivo,
    DetallesRemisionDetalles d, {
    required String syncedAt,
  }) {
    return {
      'consecutivo_remision': consecutivo,
      'op': d.op,
      'descripcion': d.descripcion,
      'cantidad': d.cantidad,
      'cant_articulos': d.cantArticulos,
      'articulos': d.articulos,
      'synced_at': syncedAt,
    };
  }

  static DetallesRemisionDetalles lineaFromRow(Map<String, Object?> row) {
    return DetallesRemisionDetalles(
      // Fix: OP TEXT en SQLite (codigo_producto / orden_produccion String).
      op: (row['op'] as String?) ?? row['op']?.toString() ?? '',
      descripcion: (row['descripcion'] as String?) ?? '',
      cantidad: (row['cantidad'] as int?) ?? 0,
      cantArticulos: (row['cant_articulos'] as int?) ?? 0,
      articulos: (row['articulos'] as String?) ?? '',
      // Fix: NC/estado no vienen del API de detalle; offline igual que online.
      noconformidad: null,
      estado: null,
      // Fix: cache SQLite aún no persiste % ni specs; offline cae a vacío.
      porcentajeInstalacion: 0,
      alto: null,
      ancho: null,
      vidrio: null,
      color: null,
    );
  }

  static RemisionDetalleMapped toMapped({
    required DetalleRemisionGeneral general,
    required List<DetallesRemisionDetalles> detalles,
  }) {
    return RemisionDetalleMapped(general: general, detalles: detalles);
  }
}
