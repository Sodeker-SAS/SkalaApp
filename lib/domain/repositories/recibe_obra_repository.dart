import 'package:skala/domain/entities/recepcion_pieza.dart';

abstract class RecibeObraRepository {
  // Fix: guarda local, envía POST /api/v1/piezas/recibe-obra o encola offline.
  Future<void> enviarRecepcion({
    required String codigoRemision,
    required List<RecepcionPieza> piezas,
    String observacion = '',
  });

  // Fix: solo guarda en local (sin POST ni cola); el envío lo hace la firma
  // RECIBIDO POR desde el tab Detalles.
  Future<void> guardarRecepcionLocal({
    required String codigoRemision,
    required List<RecepcionPieza> piezas,
  });
}
