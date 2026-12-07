import 'package:skala/core/error/app_exception.dart';
import 'package:skala/domain/entities/pieza_obra.dart';
import 'package:skala/domain/repositories/recibe_obra_repository.dart';
import 'package:skala/domain/services/recibido_pieza_reglas.dart';

// Fix: recepción del tab Detalles; por pieza se envía estado_recibe_obra
// (1 si RECIBIDO es 1 = llegó, 0 si no).
class EnviarRecibeObraUseCase {
  EnviarRecibeObraUseCase(this._repository);

  final RecibeObraRepository _repository;

  Future<void> call({
    required String codigoRemision,
    required List<PiezaObra> pieces,
    required Map<String, String> receivedByPiece,
    String observacion = '',
  }) {
    final code = codigoRemision.trim();
    if (code.isEmpty) {
      throw const ValidationException('Código de remisión obligatorio');
    }
    final piezas = RecibidoPiezaReglas.toRecepcionPiezas(
      pieces,
      receivedByPiece,
    );
    if (piezas.isEmpty) {
      throw const ValidationException('No hay piezas para recibir');
    }
    return _repository.enviarRecepcion(
      codigoRemision: code,
      piezas: piezas,
      observacion: observacion.trim(),
    );
  }
}
