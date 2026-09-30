import 'package:skala/core/error/app_exception.dart';
import 'package:skala/domain/entities/pieza_obra.dart';
import 'package:skala/domain/repositories/pieza_obra_repository.dart';

// Fix: tab Instalar de la obra; solo piezas ya recibidas en obra
// (estado_recibe_obra == 1) se pueden instalar.
class CargarPiezasObraUseCase {
  CargarPiezasObraUseCase(this._repository);

  final PiezaObraRepository _repository;

  Future<List<PiezaObra>> call({required String obraCode}) async {
    final code = obraCode.trim();
    if (code.isEmpty) {
      throw const ValidationException('Obra sin código');
    }
    final pieces = await _repository.fetchPieces(obraCode: code);
    return pieces.where((p) => p.isReceivedAtSite).toList(growable: false);
  }
}
