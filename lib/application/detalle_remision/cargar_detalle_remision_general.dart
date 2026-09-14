import 'package:skala/core/error/app_exception.dart';
import 'package:skala/domain/entities/detalles_remision/detalles_remision_general.dart';
import 'package:skala/domain/repositories/detalles_remision/detalles_remision_general_repository.dart';

class CargarDetalleRemisionGeneral {
  CargarDetalleRemisionGeneral(this._repository);
  final DetalleRemisionGeneralRepository _repository;

  // Fix: API exige consecutivo; deja de cargar mock sin contexto.
  Future<DetalleRemisionGeneral> call({required String consecutivo}) async {
    final codigo = consecutivo.trim();
    if (codigo.isEmpty) {
      throw const ValidationException('Remisión sin consecutivo');
    }
    return _repository.fetchDetalleRemisionGeneral(consecutivo: codigo);
  }
}
