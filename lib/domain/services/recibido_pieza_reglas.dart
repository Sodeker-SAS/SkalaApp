import 'package:skala/domain/entities/pieza_obra.dart';
import 'package:skala/domain/entities/recepcion_pieza.dart';
import 'package:skala/domain/entities/recibido_estado.dart';
import 'package:skala/domain/services/recibido_remision_reglas.dart';

/// Fix: reglas de RECIBIDO por pieza (tab Detalles con piezas de
/// /api/v1/piezas); lo esperado de cada pieza es 1 (llegó).
class RecibidoPiezaReglas {
  const RecibidoPiezaReglas._();

  static RecibidoEstado evaluar(
    PiezaObra piece,
    Map<String, String> receivedByPiece,
  ) {
    return RecibidoRemisionReglas.evaluarRecibido(
      receivedByPiece[piece.receptionKey] ?? '',
      RecepcionPieza.defaultExpectedQuantity,
    );
  }

  static bool piezaConDiscrepancia(
    PiezaObra piece,
    Map<String, String> receivedByPiece,
  ) {
    final estado = evaluar(piece, receivedByPiece);
    return estado == RecibidoEstado.noCoincide ||
        estado == RecibidoEstado.invalido;
  }

  static bool requiereObservacion(
    List<PiezaObra> pieces,
    Map<String, String> receivedByPiece,
  ) {
    return pieces.any((p) => piezaConDiscrepancia(p, receivedByPiece));
  }

  // Fix: FIRMAR con todas las piezas con RECIBIDO; si alguna no llegó,
  // exige observación (misma regla que antes, ahora por pieza).
  static bool puedeActivarFirma({
    required List<PiezaObra> pieces,
    required Map<String, String> receivedByPiece,
    required String observaciones,
  }) {
    if (pieces.isEmpty) return false;
    final allFilled = pieces.every(
      (p) => evaluar(p, receivedByPiece) != RecibidoEstado.vacio,
    );
    if (!allFilled) return false;
    if (requiereObservacion(pieces, receivedByPiece)) {
      return observaciones.trim().isNotEmpty;
    }
    return true;
  }

  // Fix: texto inválido cuenta como 0 → estado_recibe_obra = 0.
  static List<RecepcionPieza> toRecepcionPiezas(
    List<PiezaObra> pieces,
    Map<String, String> receivedByPiece,
  ) {
    return pieces
        .map(
          (p) => RecepcionPieza(
            productionOrder: p.productionOrder,
            piece: p.piece,
            receivedQuantity:
                int.tryParse((receivedByPiece[p.receptionKey] ?? '').trim()) ??
                0,
          ),
        )
        .toList(growable: false);
  }
}
