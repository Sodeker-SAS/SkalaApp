import 'package:skala/core/error/app_exception.dart';
import 'package:skala/domain/entities/pieza_obra.dart';
import 'package:skala/domain/repositories/pieza_obra_repository.dart';

// Fix: tab Detalles de la remisión; una fila por pieza (la OP se repite:
// 1/8, 2/8...). Sin filtrar por estado_recibe_obra: al recibir llegan en 0.
class CargarPiezasRemisionUseCase {
  CargarPiezasRemisionUseCase(this._repository);

  final PiezaObraRepository _repository;

  Future<List<PiezaObra>> call({required String remissionCode}) async {
    final code = remissionCode.trim();
    if (code.isEmpty) {
      throw const ValidationException('Código de remisión obligatorio');
    }
    final pieces = await _repository.fetchPieces(remissionCode: code);
    // Fix: mismo orden del API por OP; dentro de la OP, por número de pieza.
    final orderIndex = <String, int>{};
    for (final piece in pieces) {
      orderIndex.putIfAbsent(piece.productionOrder, () => orderIndex.length);
    }
    return [...pieces]..sort((a, b) {
      final byOrder = orderIndex[a.productionOrder]!.compareTo(
        orderIndex[b.productionOrder]!,
      );
      return byOrder != 0 ? byOrder : a.piece.compareTo(b.piece);
    });
  }
}
