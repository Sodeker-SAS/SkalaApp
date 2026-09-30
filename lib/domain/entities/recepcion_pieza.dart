// Fix: recepción por pieza para POST /api/v1/piezas/recibe-obra; en el tab
// Detalles cada fila es una pieza física (se espera 1); en el escáner se
// espera la `cantidad` de la etiqueta.
class RecepcionPieza {
  const RecepcionPieza({
    required this.productionOrder,
    required this.piece,
    required this.receivedQuantity,
    this.expectedQuantity = defaultExpectedQuantity,
  });

  static const defaultExpectedQuantity = 1;

  final String productionOrder;
  final int piece;
  // Fix: lo digitado en RECIBIDO; solo se guarda en local (lock/reapertura).
  final int receivedQuantity;
  final int expectedQuantity;

  String get receptionKey => '$productionOrder-P$piece';

  // Fix: estado_recibe_obra = 1 si RECIBIDO coincide con lo esperado, si no 0.
  bool get isReceivedAtSite => receivedQuantity == expectedQuantity;
}
