import 'package:skala/domain/entities/noconformidad/novedad_instalacion.dart';
import 'package:skala/domain/entities/seguimiento/seguimiento_adjunto.dart';

abstract class NovedadInstalacionRepository {
  Future<List<NovedadInstalacion>> fetchByProductionOrder(
    String productionOrder,
  );

  // Fix: mismo modelo de adjunto que seguimientos (se muestra por url).
  Future<List<SeguimientoAdjunto>> fetchAttachments(int novedadCode);
}
