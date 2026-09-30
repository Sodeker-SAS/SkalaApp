// Fix: recepción por pieza para POST /api/v1/piezas/recibe-obra; cada fila de
// /piezas es una pieza física: RECIBIDO 1 = llegó, cualquier otro valor = no.
class RecepcionPieza {
  const RecepcionPieza({
    required this.productionOrder,
    required this.piece,
    required this.receivedQuantity,
  });

  static const expectedQuantity = 1;

  final String productionOrder;
  final int piece;
  // Fix: lo digitado en RECIBIDO; solo se guarda en local (lock/reapertura).
  final int receivedQuantity;

  String get receptionKey => '$productionOrder-P$piece';

  // Fix: estado_recibe_obra = 1 si RECIBIDO es 1, si no 0.
  bool get isReceivedAtSite => receivedQuantity == expectedQuantity;
}
