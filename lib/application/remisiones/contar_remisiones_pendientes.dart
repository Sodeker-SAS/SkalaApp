import 'package:skala/domain/repositories/remision_repository.dart';
import 'package:skala/domain/services/remision_pendiente_reglas.dart';

class ContarRemisionesPendientesUseCase {
  ContarRemisionesPendientesUseCase(this._repository);
  final RemisionRepository _repository;

  // Fix: conteo por contrato (mismo consecutivo_obra del listado).
  Future<int> call({required String consecutivoObra}) async {
    final remisiones = await _repository.fetchRemisiones(
      consecutivoObra: consecutivoObra,
    );
    return RemisionPendienteReglas.contarPendientes(remisiones);
  }
}
