import 'package:skala/domain/entities/recepcion_pieza.dart';

/// Fix: arma `ordenes` de POST /api/v1/piezas/recibe-obra con UN elemento por
/// OP (el backend responde 422 "orden de producción repetida" si una OP va dos
/// veces). Si la OP tiene piezas recibidas se envían solo esas con estado 1;
/// las que no llegaron quedan en 0 por defecto en el backend y van en la NC.
/// Si no llegó ninguna, se envían todas con estado 0.
List<Map<String, dynamic>> buildRecibeObraOrders(List<RecepcionPieza> piezas) {
  final received = <String, Set<int>>{};
  final missing = <String, Set<int>>{};
  for (final pieza in piezas) {
    final target = pieza.isReceivedAtSite ? received : missing;
    target.putIfAbsent(pieza.productionOrder, () => <int>{}).add(pieza.piece);
  }
  final orders = <String>{...received.keys, ...missing.keys};
  return [
    for (final order in orders)
      {
        'orden_produccion': order,
        'piezas': (received[order] ?? missing[order]!).toList()..sort(),
        'estado_recibe_obra': received.containsKey(order) ? 1 : 0,
      },
  ];
}
