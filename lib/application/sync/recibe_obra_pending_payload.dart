import 'package:skala/core/error/app_exception.dart';
import 'package:skala/domain/entities/recepcion_pieza.dart';

// Fix: lee el payload encolado de recibe-obra (fuera de FlushPendingSync por
// el límite de 300 líneas); inválido → lanza y queda en cola.
List<RecepcionPieza> parseRecibeObraPiezas(Map<String, dynamic> payload) {
  final raw = payload['piezas'];
  if (raw is! List) {
    throw const ValidationException('Payload de recepción de piezas inválido');
  }
  final piezas = raw
      .whereType<Map>()
      .map(
        (e) => RecepcionPieza(
          productionOrder: (e['orden_produccion']?.toString() ?? '').trim(),
          piece: (e['pieza'] as num?)?.toInt() ?? 0,
          receivedQuantity: (e['cantidad_recibida'] as num?)?.toInt() ?? 0,
          expectedQuantity:
              (e['cantidad_esperada'] as num?)?.toInt() ??
              RecepcionPieza.defaultExpectedQuantity,
        ),
      )
      .where((p) => p.productionOrder.isNotEmpty && p.piece > 0)
      .toList();
  if (piezas.isEmpty) {
    throw const ValidationException('Recepción sin piezas válidas');
  }
  return piezas;
}
