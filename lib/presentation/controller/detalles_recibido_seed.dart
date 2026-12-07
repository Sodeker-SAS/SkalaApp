import 'package:skala/core/text/display_text_normalizer.dart';
import 'package:skala/domain/entities/pieza_obra.dart';
import 'package:skala/domain/entities/recepcion_registrada.dart';

// Refactor: auditoría 2026-09-28 (P3-11) — siembra de cantidades recibidas
// (local o API) fuera de DetallesRemisionDetallesController.
class DetallesRecibidoSeed {
  DetallesRecibidoSeed._();

  // Fix: bloquear solo si la recepción local cubre todas las piezas
  // (recepción completa con firma); la tabla local guarda OP + pieza.
  static bool coversAllPieces(
    RecepcionRegistrada registrada,
    List<PiezaObra> pieces,
  ) {
    if (pieces.isEmpty) return false;
    final receivedKeys = registrada.etiquetas
        .map((e) => normalizeDisplayText(e.codigoProducto))
        .toSet();
    return pieces.every(
      (p) => receivedKeys.contains(normalizeDisplayText(p.receptionKey)),
    );
  }

  /// Copia las cantidades de la recepción local; devuelve su observación
  /// (sin espacios) o `null` si viene vacía.
  static String? applyRecepcion(
    Map<String, String> recibidoPorOp,
    RecepcionRegistrada registrada,
  ) {
    for (final etiqueta in registrada.etiquetas) {
      final op = normalizeDisplayText(etiqueta.codigoProducto);
      if (op.isEmpty) continue;
      recibidoPorOp[op] = etiqueta.cantidadRecibida.toString();
    }
    final observacion = registrada.observacion.trim();
    return observacion.isEmpty ? null : observacion;
  }

  // Fix: pieza con estado_recibe_obra == 1 → RECIBIDO 1 (verde); con firma
  // del instalador y estado 0 → "0" (no llegó); sin firma queda vacío.
  static void seedFromPieces(
    Map<String, String> recibidoPorOp,
    List<PiezaObra> pieces, {
    required bool hasRecibidoFirma,
  }) {
    for (final piece in pieces) {
      if (piece.isReceivedAtSite) {
        recibidoPorOp[piece.receptionKey] = '1';
      } else if (hasRecibidoFirma) {
        recibidoPorOp[piece.receptionKey] = '0';
      }
    }
  }
}
