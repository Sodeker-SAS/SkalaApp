import 'package:skala/core/text/display_text_normalizer.dart';
import 'package:skala/domain/entities/pieza_obra.dart';
import 'package:skala/domain/repositories/recepcion_remision_repository.dart';

// Fix: el recibido del escáner queda en local hasta la firma RECIBIDO POR;
// indica si la pieza ya está guardada para no dejar recibirla otra vez.
class PiezaRecibidaLocalmenteUseCase {
  PiezaRecibidaLocalmenteUseCase(this._repository);

  final RecepcionRemisionRepository _repository;

  Future<bool> call({
    required String codigoRemision,
    required PiezaObra piece,
  }) async {
    final code = codigoRemision.trim();
    if (code.isEmpty) return false;
    final registrada = await _repository.leerRegistrada(code);
    if (registrada == null) return false;
    final key = _normalize(piece.receptionKey);
    return registrada.etiquetas.any((e) => _normalize(e.codigoProducto) == key);
  }

  static String _normalize(String value) =>
      normalizeDisplayText(value).toUpperCase();
}
