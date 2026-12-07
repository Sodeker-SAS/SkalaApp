import 'package:skala/core/error/app_exception.dart';
import 'package:skala/domain/entities/etiqueta.dart';
import 'package:skala/domain/entities/pieza_obra.dart';
import 'package:skala/domain/repositories/pieza_obra_repository.dart';

// Fix: al escanear, la etiqueta trae remisión + OP + pieza; con eso se
// consulta GET /api/v1/piezas para mostrar la pieza (total, descripción y
// estado_recibe_obra). Solo en línea.
class BuscarPiezaEscaneadaUseCase {
  BuscarPiezaEscaneadaUseCase(this._repository);

  final PiezaObraRepository _repository;

  Future<PiezaObra> call(Etiqueta etiqueta) async {
    final remissionCode = etiqueta.consecutivoRemision.trim();
    final productionOrder = etiqueta.ordenProduccion.trim();
    if (remissionCode.isEmpty || productionOrder.isEmpty) {
      throw const ValidationException(
        'La etiqueta no trae remisión u orden de producción',
      );
    }

    final List<PiezaObra> pieces;
    try {
      pieces = await _repository.fetchPieces(
        remissionCode: remissionCode,
        productionOrder: productionOrder,
        piece: etiqueta.pieza,
      );
    } on NetworkException catch (e) {
      throw NetworkException(
        'Se necesita conexión para consultar la pieza',
        cause: e,
      );
    }

    for (final piece in pieces) {
      if (piece.productionOrder.trim() == productionOrder &&
          piece.piece == etiqueta.pieza) {
        return piece;
      }
    }
    throw const ValidationException('La pieza no se encontró en la remisión');
  }
}
