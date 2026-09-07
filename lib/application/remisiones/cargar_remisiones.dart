import 'package:skala/core/error/app_exception.dart';
import 'package:skala/domian/entities/remision.dart';
import 'package:skala/domian/repositories/remision_repository.dart';

class CargarRemisionesUseCase {
  CargarRemisionesUseCase(this._repository);

  final RemisionRepository _repository;

  Future<List<Remision>> call({required String consecutivoObra}) async {
    final codigo = consecutivoObra.trim();
    if (codigo.isEmpty) {
      throw const ValidationException('Contrato sin consecutivo');
    }
    return _repository.fetchRemisiones(consecutivoObra: codigo);
  }
}
