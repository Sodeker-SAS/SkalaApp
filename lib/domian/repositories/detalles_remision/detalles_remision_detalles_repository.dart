import 'package:skala/domian/entities/detalles_remision/detalles_remision_detalles.dart';

abstract class DetallesRemisionDetallesRepository {
  Future<List<DetallesRemisionDetalles>> fetchDetalleRemisionDetalles();
  Future<DetallesRemisionDetalles?> obtenerPorOp(int op);
}
