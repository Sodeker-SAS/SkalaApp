import 'package:skala/domain/entities/detalles_remision/detalles_remision_detalles.dart';
import 'package:skala/domain/entities/pieza_obra.dart';
import 'package:skala/domain/entities/recibido_estado.dart';
import 'package:skala/domain/services/recibido_pieza_reglas.dart';
import 'package:skala/domain/services/recibido_remision_reglas.dart';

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

  // Fix: variantes por pieza para el tab Detalles (piezas de /api/v1/piezas).
  bool requiereObservacionPorPieza({
    required List<PiezaObra> pieces,
    required Map<String, String> receivedByPiece,
  }) {
    return RecibidoPiezaReglas.requiereObservacion(pieces, receivedByPiece);
  }

  bool puedeActivarFirmaPorPieza({
    required List<PiezaObra> pieces,
    required Map<String, String> receivedByPiece,
    required String observaciones,
  }) {
    return RecibidoPiezaReglas.puedeActivarFirma(
      pieces: pieces,
      receivedByPiece: receivedByPiece,
      observaciones: observaciones,
    );
  }
}
