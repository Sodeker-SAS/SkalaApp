import 'package:skala/domain/entities/detalles_remision/detalles_remision_detalles.dart';
import 'package:skala/domain/entities/recibido_estado.dart';

/// Reglas de negocio para RECIBIDO vs CANTIDAD en detalle de remisión.
class RecibidoRemisionReglas {
  const RecibidoRemisionReglas._();

  // Fix: evaluación pura de dominio; el controller solo guarda estado editable.
  static RecibidoEstado evaluarRecibido(String texto, int cantidadEsperada) {
    final text = texto.trim();
    if (text.isEmpty) return RecibidoEstado.vacio;

    final recibido = int.tryParse(text);
    if (recibido == null) return RecibidoEstado.invalido;
    if (recibido == cantidadEsperada) return RecibidoEstado.coincide;

    return RecibidoEstado.noCoincide;
  }

  // Fix: regla por pieza; la NC desde la observación incluye solo estas piezas.
  static bool piezaConDiscrepancia(
    DetallesRemisionDetalles detalle,
    Map<String, String> recibidoPorOp,
  ) {
    final estado = evaluarRecibido(
      recibidoPorOp[detalle.recepcionKey] ?? '',
      detalle.cantidad,
    );
    return estado == RecibidoEstado.noCoincide ||
        estado == RecibidoEstado.invalido;
  }

  static bool hayDiscrepancia(
    List<DetallesRemisionDetalles> detalles,
    Map<String, String> recibidoPorOp,
  ) {
    return detalles.any((d) => piezaConDiscrepancia(d, recibidoPorOp));
  }

  static bool requiereObservacion(
    List<DetallesRemisionDetalles> detalles,
    Map<String, String> recibidoPorOp,
  ) {
    return hayDiscrepancia(detalles, recibidoPorOp);
  }

  static bool puedeActivarFirma({
    required List<DetallesRemisionDetalles> detalles,
    required Map<String, String> recibidoPorOp,
    required String observaciones,
  }) {
    if (detalles.isEmpty) return false;

    final todosConRecibido = detalles.every(
      (d) =>
          evaluarRecibido(recibidoPorOp[d.recepcionKey] ?? '', d.cantidad) !=
          RecibidoEstado.vacio,
    );
    if (!todosConRecibido) return false;

    if (hayDiscrepancia(detalles, recibidoPorOp)) {
      return observaciones.trim().isNotEmpty;
    }

    return true;
  }
}
