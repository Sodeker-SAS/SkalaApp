import 'package:skala/core/text/display_text_normalizer.dart';
import 'package:skala/domain/entities/detalles_remision/detalles_remision_detalles.dart';
import 'package:skala/domain/entities/recepcion_registrada.dart';

// Refactor: auditoría 2026-09-28 (P3-11) — siembra de cantidades recibidas
// (local o API) fuera de DetallesRemisionDetallesController.
class DetallesRecibidoSeed {
  DetallesRecibidoSeed._();

  // Fix: bloquear solo si la recepción local cubre todos los artículos
  // (recepción completa con firma), no por una etiqueta suelta.
  static bool coversAllItems(
    RecepcionRegistrada registrada,
    List<DetallesRemisionDetalles> detalles,
  ) {
    if (detalles.isEmpty) return false;
    final receivedOps = registrada.etiquetas
        .map((e) => normalizeDisplayText(e.codigoProducto))
        .toSet();
    return detalles.every((item) => receivedOps.contains(item.recepcionKey));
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

  static void seedFromApi(
    Map<String, String> recibidoPorOp,
    List<DetallesRemisionDetalles> detalles, {
    required bool hasRecibidoFirma,
  }) {
    for (final item in detalles) {
      final received = item.cantidadRecibida;
      if (received == null) continue;
      // Fix: 0 por defecto del API → vacío; con firma del instalador (RECIBIDO POR) mostrar 0.
      if (received == 0 && !hasRecibidoFirma) continue;
      recibidoPorOp[item.recepcionKey] = received.toString();
    }
  }
}
