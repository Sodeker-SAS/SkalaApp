import 'package:skala/domian/entities/detalles_remision/detalles_remision_general.dart';

abstract class DetalleRemisionGeneralRepository {
  // Fix: un encabezado por GET /remision/{consecutivo} (ya no lista mock).
  Future<DetalleRemisionGeneral> fetchDetalleRemisionGeneral({
    required String consecutivo,
  });
}
