import 'package:flutter/material.dart';
import 'package:skala/domian/entities/detalles_remision/detalles_remision_detalles.dart';
import 'package:skala/presentation/theme/app_color.dart';

enum RecibidoEstado { vacio, coincide, noCoincide, invalido }

// Fix: estado editable de RECIBIDO por OP y color del botón CANTIDAD viven en presentation/controller.
class DetallesRemisionDetallesController extends ChangeNotifier {
  final Map<int, String> _recibidoPorOp = {};

  String recibidoDe(int op) => _recibidoPorOp[op] ?? '';

  void actualizarRecibido(int op, String value) {
    _recibidoPorOp[op] = value;
    notifyListeners();
  }

  RecibidoEstado estadoRecibido(int op, int cantidadEsperada) {
    final text = recibidoDe(op).trim();
    if (text.isEmpty) return RecibidoEstado.vacio;

    final recibido = int.tryParse(text);
    if (recibido == null) return RecibidoEstado.invalido;
    if (recibido == cantidadEsperada) return RecibidoEstado.coincide;

    return RecibidoEstado.noCoincide;
  }

  Color colorCantidadButton(int op, int cantidadEsperada) {
    return switch (estadoRecibido(op, cantidadEsperada)) {
      RecibidoEstado.vacio => AppColors.primary,
      RecibidoEstado.coincide => AppColors.success,
      RecibidoEstado.noCoincide || RecibidoEstado.invalido => AppColors.danger,
    };
  }

  bool activarFirma(List<DetallesRemisionDetalles> detalles) {
    if (detalles.isEmpty) return false;

    return detalles.every(
      (d) => estadoRecibido(d.op, d.cantidad) != RecibidoEstado.vacio,
    );
  }
}
