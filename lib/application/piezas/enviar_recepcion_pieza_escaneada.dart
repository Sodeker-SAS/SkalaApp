import 'package:skala/core/error/app_exception.dart';
import 'package:skala/domain/entities/etiqueta.dart';
import 'package:skala/domain/entities/pieza_obra.dart';
import 'package:skala/domain/entities/recepcion_pieza.dart';
import 'package:skala/domain/repositories/recibe_obra_repository.dart';

// Fix: recibir desde el escáner usa POST /api/v1/piezas/recibe-obra (antes
// POST /remision/{codigo}/recepcion); estado 1 si RECIBIDO = cantidad de la
// etiqueta, si no 0. Misma cola offline que el tab Detalles.
class EnviarRecepcionPiezaEscaneadaUseCase {
  EnviarRecepcionPiezaEscaneadaUseCase(this._repository);

  final RecibeObraRepository _repository;

  Future<void> call({
    required Etiqueta etiqueta,
    required PiezaObra piece,
    required int receivedQuantity,
  }) {
    if (receivedQuantity < 0) {
      throw const ValidationException('Cantidad recibida inválida');
    }
    final code = etiqueta.consecutivoRemision.trim();
    if (code.isEmpty) {
      throw const ValidationException('Código de remisión obligatorio');
    }
    return _repository.enviarRecepcion(
      codigoRemision: code,
      piezas: [
        RecepcionPieza(
          productionOrder: piece.productionOrder,
          piece: piece.piece,
          receivedQuantity: receivedQuantity,
          expectedQuantity: etiqueta.cantidad,
        ),
      ],
    );
  }
}
