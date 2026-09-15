import 'package:skala/core/error/app_exception.dart';
import 'package:skala/domain/entities/remision.dart';
import 'package:skala/domain/repositories/remision_repository.dart';

class CargarRemisionesPorConductorUseCase {
  CargarRemisionesPorConductorUseCase(this._repository);

  final RemisionRepository _repository;

  Future<List<Remision>> call({required String identificacion}) async {
    final id = identificacion.trim();
    if (id.isEmpty) {
      throw const ValidationException('Identificación de conductor vacía');
    }
    return _repository.fetchRemisionesPorConductor(identificacion: id);
  }
}
