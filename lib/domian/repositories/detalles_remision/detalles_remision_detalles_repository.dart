import 'package:skala/domian/entities/detalles_remision/detalles_remision_detalles.dart';

abstract class DetallesRemisionDetallesRepository {
  // Fix: líneas del mismo GET; requiere consecutivo de remisión.
  Future<List<DetallesRemisionDetalles>> fetchDetalleRemisionDetalles({
    required String consecutivo,
  });

  // Fix: NC lista OPs del último GET /remision sin volver a pedir consecutivo.
  Future<List<DetallesRemisionDetalles>> fetchDetalleRemisionDetallesCacheados();

  Future<DetallesRemisionDetalles?> obtenerPorOp(String op);
}
