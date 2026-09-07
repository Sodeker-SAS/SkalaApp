import 'package:skala/core/text/display_text_normalizer.dart';
import 'package:skala/domian/entities/remision.dart';
import 'package:skala/domian/repositories/remision_repository.dart';

class ObtenerRemisionPorCodigoUseCase {
  ObtenerRemisionPorCodigoUseCase(this._repository);
  final RemisionRepository _repository;

  // Fix: el QR devuelve String; se normaliza a mayúsculas como en las entidades.
  Future<Remision?> call(String codigoEscaneado) async {
    final normalizado = normalizeDisplayText(codigoEscaneado);
    if (normalizado.isEmpty) return null;

    return _repository.obtenerRemisionPorCodigo(normalizado);
  }
}
