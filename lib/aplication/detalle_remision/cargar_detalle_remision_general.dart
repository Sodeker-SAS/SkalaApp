import 'package:skala/domian/entities/detalles_remision/detalles_remision_general.dart';
import 'package:skala/domian/repositories/detalles_remision/detalles_remision_general_repository.dart';

class CargarDetalleRemisionGeneral {
  CargarDetalleRemisionGeneral(this._repository);
  final DetalleRemisionGeneralRepository _repository;

  Future<List<DetalleRemisionGeneral>> call() async {
    return _repository.fetchDetalleRemisionGeneral();
  }
}
