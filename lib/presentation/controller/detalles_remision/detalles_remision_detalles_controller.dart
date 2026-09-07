import 'package:flutter/material.dart';
import 'package:skala/application/detalle_remision/validar_firma_remision.dart';
import 'package:skala/domian/entities/detalles_remision/detalles_remision_detalles.dart';
import 'package:skala/domian/entities/recibido_estado.dart';
import 'package:skala/presentation/utils/recibido_estado_color_utils.dart';

// Refactor: solo estado editable de pantalla; reglas en domian + ValidarFirmaRemisionUseCase.
class DetallesRemisionDetallesController extends ChangeNotifier {
  DetallesRemisionDetallesController(this._validarFirmaRemision);

  final ValidarFirmaRemisionUseCase _validarFirmaRemision;
  final Map<int, String> _recibidoPorOp = {};
  String _observaciones = '';

  String get observaciones => _observaciones;

  String recibidoDe(int op) => _recibidoPorOp[op] ?? '';

  void actualizarRecibido(int op, String value) {
    _recibidoPorOp[op] = value;
    notifyListeners();
  }

  void actualizarObservaciones(String value) {
    _observaciones = value;
    notifyListeners();
  }

  bool requiereObservacion(List<DetallesRemisionDetalles> detalles) {
    return _validarFirmaRemision.requiereObservacion(
      detalles: detalles,
      recibidoPorOp: _recibidoPorOp,
    );
  }

  RecibidoEstado estadoRecibido(int op, int cantidadEsperada) {
    return _validarFirmaRemision.evaluarRecibido(
      recibidoDe(op),
      cantidadEsperada,
    );
  }

  Color colorCantidadButton(int op, int cantidadEsperada) {
    return RecibidoEstadoColorUtils.colorDe(
      estadoRecibido(op, cantidadEsperada),
    );
  }

  bool activarFirma(List<DetallesRemisionDetalles> detalles) {
    return _validarFirmaRemision.puedeActivarFirma(
      detalles: detalles,
      recibidoPorOp: _recibidoPorOp,
      observaciones: _observaciones,
    );
  }
}
