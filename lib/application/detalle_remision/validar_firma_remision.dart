import 'package:skala/domian/entities/detalles_remision/detalles_remision_detalles.dart';
import 'package:skala/domian/entities/recibido_estado.dart';
import 'package:skala/domian/services/recibido_remision_reglas.dart';

class ValidarFirmaRemisionUseCase {
  const ValidarFirmaRemisionUseCase();

  RecibidoEstado evaluarRecibido(String texto, int cantidadEsperada) {
    return RecibidoRemisionReglas.evaluarRecibido(texto, cantidadEsperada);
  }

  bool requiereObservacion({
    required List<DetallesRemisionDetalles> detalles,
    required Map<String, String> recibidoPorOp,
  }) {
    return RecibidoRemisionReglas.requiereObservacion(detalles, recibidoPorOp);
  }

  bool puedeActivarFirma({
    required List<DetallesRemisionDetalles> detalles,
    required Map<String, String> recibidoPorOp,
    required String observaciones,
  }) {
    return RecibidoRemisionReglas.puedeActivarFirma(
      detalles: detalles,
      recibidoPorOp: recibidoPorOp,
      observaciones: observaciones,
    );
  }
}
