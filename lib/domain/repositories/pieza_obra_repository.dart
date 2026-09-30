import 'package:skala/domain/entities/pieza_obra.dart';

abstract class PiezaObraRepository {
  // Fix: GET /api/v1/piezas acepta codigo_obra y/o codigo_remision.
  Future<List<PiezaObra>> fetchPieces({
    String? obraCode,
    String? remissionCode,
  });
}
