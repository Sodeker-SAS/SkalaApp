import 'package:skala/domain/entities/seguimiento/seguimiento_adjunto.dart';
import 'package:skala/domain/entities/seguimiento/seguimiento_obra.dart';

abstract class SeguimientoObraRepository {
  Future<List<SeguimientoObra>> fetchByProject(String projectCode);

  Future<List<SeguimientoObra>> fetchByRemision(String remisionCode);

  Future<List<SeguimientoAdjunto>> fetchAttachments(int trackingCode);
}
