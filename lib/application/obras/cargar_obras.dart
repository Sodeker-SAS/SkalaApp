import 'package:skala/domian/entities/obra.dart';
import 'package:skala/domian/repositories/obra_repository.dart';

class CargarObrasUseCase {
  CargarObrasUseCase(this._repository);
  final ObraRepository _repository;

  Future<List<Obra>> call() async {
    return _repository.fetchObras();
  }
}
