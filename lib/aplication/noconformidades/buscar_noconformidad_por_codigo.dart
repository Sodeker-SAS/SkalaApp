import 'package:skala/core/text/display_text_normalizer.dart';
import 'package:skala/domian/entities/noconformidad/noconformidad.dart';
import 'package:skala/domian/repositories/noconformidad_repository.dart';

// Fix: el QR solo entrega un String; la fuente real es detalles remisión vía el repo NC.
class BuscarNoconformidadPorCodigoUseCase {
  BuscarNoconformidadPorCodigoUseCase(this._repository);

  final NoconformidadRepository _repository;

  Future<Noconformidad?> call(String codigoEscaneado) async {
    final normalizado = normalizeDisplayText(codigoEscaneado);
    final op = int.tryParse(normalizado);
    if (op == null) return null;

    return _repository.obtenerPorOp(op);
  }
}
