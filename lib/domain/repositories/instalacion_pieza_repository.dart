import 'package:skala/domain/entities/avance_instalacion_pieza.dart';

abstract class InstalacionPiezaRepository {
  // Fix: POST /api/v1/orden-produccion/{op}/pieza/{pieza}/porcentaje-instalacion.
  Future<void> enviarAvance(AvanceInstalacionPieza avance);
}
