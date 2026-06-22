import 'package:skala/domian/entities/remision.dart';
import 'package:skala/domian/repositories/remision_repository.dart';

class CargarRemisionesUseCase {
  CargarRemisionesUseCase(this._repository);
  final RemisionRepository _repository;

  Future<List<Remision>> call() async {
    return _repository.fetchRemisiones();
  }
}
