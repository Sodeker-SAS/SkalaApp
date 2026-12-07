import 'package:skala/domain/entities/pieza_obra.dart';

abstract class PiezaObraRepository {
  // Fix: GET /api/v1/piezas acepta codigo_obra, codigo_remision,
  // orden_produccion y pieza (combinables).
  Future<List<PiezaObra>> fetchPieces({
    String? obraCode,
    String? remissionCode,
    String? productionOrder,
    int? piece,
  });
}
