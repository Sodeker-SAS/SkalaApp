import 'package:skala/domian/entities/detalles_remision/detalles_remision_detalles.dart';
import 'package:skala/domian/repositories/detalles_remision/detalles_remision_detalles_repository.dart';

class CargarDetallesRemisionDetalles {
  CargarDetallesRemisionDetalles(this._repository);
  // Fix: se usaba la entidad DetalleRemisionGeneral como repo; el contrato es DetallesRemisionDetallesRepository.
  final DetallesRemisionDetallesRepository _repository;

  Future<List<DetallesRemisionDetalles>> call() async {
    return _repository.fetchDetalleRemisionDetalles();
  }
}
