import 'package:skala/core/text/display_text_normalizer.dart';
import 'package:skala/domain/entities/noconformidad/noconformidad.dart';
import 'package:skala/domain/repositories/noconformidad_repository.dart';

// Fix: el QR solo entrega un String; la fuente real es detalles remisión vía el repo NC.
class BuscarNoconformidadPorCodigoUseCase {
  BuscarNoconformidadPorCodigoUseCase(this._repository);

  final NoconformidadRepository _repository;

  Future<Noconformidad?> call(String codigoEscaneado) async {
    // Fix: OP es String; no parsear a int (orden_produccion alfanumérico/largo).
    final code = normalizeDisplayText(codigoEscaneado);
    if (code.isEmpty) return null;

    return _repository.obtenerPorOp(code);
  }
}
