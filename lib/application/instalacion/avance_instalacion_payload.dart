import 'package:skala/core/error/app_exception.dart';
import 'package:skala/domain/entities/avance_instalacion_pieza.dart';

// Fix: payload de la cola typePorcentaje para el envío por pieza; lo escribe
// GuardarInstalacionUseCase y lo lee FlushPendingSync (fuera del flush por
// el límite de 300 líneas). Las entradas viejas solo traen 'codigo'.
class AvanceInstalacionPayload {
  const AvanceInstalacionPayload._();

  static const _localKey = 'localKey';

  static bool esPorPieza(Map<String, dynamic> payload) =>
      payload.containsKey('orden_produccion');

  static Map<String, dynamic> toPayload(
    AvanceInstalacionPieza avance, {
    required String localKey,
  }) => {
    _localKey: localKey,
    'orden_produccion': avance.productionOrder,
    'pieza': avance.piece,
    'porcentaje': avance.percentage,
    'estado': avance.status,
    'proceso': avance.steps,
  };

  static String localKey(Map<String, dynamic> payload) =>
      (payload[_localKey] as String? ?? '').trim();

  static AvanceInstalacionPieza fromPayload(Map<String, dynamic> payload) {
    final productionOrder = (payload['orden_produccion']?.toString() ?? '')
        .trim();
    final piece = (payload['pieza'] as num?)?.toInt() ?? 0;
    final percentage = (payload['porcentaje'] as num?)?.toDouble();
    if (productionOrder.isEmpty || piece <= 0 || percentage == null) {
      throw const ValidationException('Payload de porcentaje inválido');
    }
    return AvanceInstalacionPieza(
      productionOrder: productionOrder,
      piece: piece,
      percentage: percentage,
      status: (payload['estado'] as num?)?.toInt() ?? 0,
      steps: [
        for (final step in (payload['proceso'] as List?) ?? const [])
          if (step is String) step,
      ],
    );
  }
}
