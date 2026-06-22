import 'package:skala/domian/entities/remision.dart';
import 'package:skala/domian/repositories/remision_repository.dart';

class ObtenerRemisionPorCodigoUseCase {
  ObtenerRemisionPorCodigoUseCase(this._repository);
  final RemisionRepository _repository;

  // Fix: el QR devuelve String; se normaliza antes de buscar en el repositorio.
  Future<Remision?> call(String codigoEscaneado) async {
    final normalizado = codigoEscaneado.trim();
    if (normalizado.isEmpty) return null;

    return _repository.obtenerRemisionPorCodigo(normalizado);
  }
}
