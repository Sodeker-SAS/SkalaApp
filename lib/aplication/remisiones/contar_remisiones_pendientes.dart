import 'package:skala/domian/repositories/remision_repository.dart';
import 'package:skala/domian/services/remision_pendiente_reglas.dart';

class ContarRemisionesPendientesUseCase {
  ContarRemisionesPendientesUseCase(this._repository);
  final RemisionRepository _repository;
  Future<int> call() async {
    final remisiones = await _repository.fetchRemisiones();
    return RemisionPendienteReglas.contarPendientes(remisiones);
  }
}
