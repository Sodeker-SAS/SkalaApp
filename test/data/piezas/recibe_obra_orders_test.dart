import 'package:flutter_test/flutter_test.dart';
import 'package:skala/data/piezas/datasources/recibe_obra_orders.dart';
import 'package:skala/domain/entities/recepcion_pieza.dart';

RecepcionPieza _piece(String order, int piece, int received) =>
    RecepcionPieza(
      productionOrder: order,
      piece: piece,
      receivedQuantity: received,
    );

void main() {
  test('OP con piezas mixtas va una sola vez, solo con las recibidas', () {
    // Caso real del 422: 0000017003 tenía pieza 1 recibida y pieza 2 no.
    final orders = buildRecibeObraOrders([
      _piece('000001700132', 1, 1),
      _piece('000001700132', 2, 1),
      _piece('0000017003', 1, 1),
      _piece('0000017003', 2, 0),
    ]);

    expect(orders, [
      {
        'orden_produccion': '000001700132',
        'piezas': [1, 2],
        'estado_recibe_obra': 1,
      },
      {
        'orden_produccion': '0000017003',
        'piezas': [1],
        'estado_recibe_obra': 1,
      },
    ]);
  });

  test('OP sin piezas recibidas se envía completa con estado 0', () {
    final orders = buildRecibeObraOrders([
      _piece('A', 2, 0),
      _piece('A', 1, 0),
    ]);

    expect(orders, [
      {
        'orden_produccion': 'A',
        'piezas': [1, 2],
        'estado_recibe_obra': 0,
      },
    ]);
  });

  test('ninguna OP se repite y no hay piezas duplicadas', () {
    final orders = buildRecibeObraOrders([
      _piece('A', 1, 1),
      _piece('A', 1, 1),
      _piece('B', 3, 0),
      _piece('A', 2, 0),
      _piece('B', 1, 1),
    ]);
    final ops = orders.map((o) => o['orden_produccion']).toList();

    expect(ops.toSet().length, ops.length);
    expect(orders, [
      {
        'orden_produccion': 'A',
        'piezas': [1],
        'estado_recibe_obra': 1,
      },
      {
        'orden_produccion': 'B',
        'piezas': [1],
        'estado_recibe_obra': 1,
      },
    ]);
  });
}
