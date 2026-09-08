import 'package:skala/domian/entities/detalles_remision/detalles_remision_general.dart';

abstract class DetalleRemisionGeneralRepository {
  // Fix: un encabezado por GET /remision/{consecutivo} (ya no lista mock).
  Future<DetalleRemisionGeneral> fetchDetalleRemisionGeneral({
    required String consecutivo,
  });

  /// Fix: evita GET si ya hay detalle en SQLite (protege rate limit API).
  Future<bool> tieneDetalleLocal({required String consecutivo});
}
