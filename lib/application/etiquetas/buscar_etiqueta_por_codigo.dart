import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/text/display_text_normalizer.dart';
import 'package:skala/domian/entities/etiqueta.dart';
import 'package:skala/domian/repositories/etiqueta_repository.dart';

class BuscarEtiquetaPorCodigoUseCase {
  BuscarEtiquetaPorCodigoUseCase(this._repository);

  final EtiquetaRepository _repository;

  Future<Etiqueta> call(String scannedCode) async {
    final code = normalizeDisplayText(scannedCode);
    if (code.isEmpty) {
      throw const ValidationException('Código de etiqueta vacío');
    }
    return _repository.obtenerPorCodigo(code);
  }
}
