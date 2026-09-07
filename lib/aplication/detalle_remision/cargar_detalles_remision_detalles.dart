import 'package:skala/core/error/app_exception.dart';
import 'package:skala/domian/entities/detalles_remision/detalles_remision_detalles.dart';
import 'package:skala/domian/repositories/detalles_remision/detalles_remision_detalles_repository.dart';

class CargarDetallesRemisionDetalles {
  CargarDetallesRemisionDetalles(this._repository);
  final DetallesRemisionDetallesRepository _repository;

  // Fix: mismas líneas del GET /remision/{consecutivo}.
  Future<List<DetallesRemisionDetalles>> call({
    required String consecutivo,
  }) async {
    final codigo = consecutivo.trim();
    if (codigo.isEmpty) {
      throw const ValidationException('Remisión sin consecutivo');
    }
    return _repository.fetchDetalleRemisionDetalles(consecutivo: codigo);
  }

  // Fix: FAB NC usa OPs del último detalle abierto en info_estructura.
  Future<List<DetallesRemisionDetalles>> desdeCache() {
    return _repository.fetchDetalleRemisionDetallesCacheados();
  }
}
