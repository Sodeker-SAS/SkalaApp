import 'package:flutter/material.dart';
import 'package:skala/application/detalle_remision/enviar_recepcion_remision.dart';
import 'package:skala/application/detalle_remision/validar_firma_remision.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/error/error_mapper.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domian/entities/detalles_remision/detalles_remision_detalles.dart';
import 'package:skala/domian/entities/recibido_estado.dart';
import 'package:skala/presentation/utils/recibido_estado_color_utils.dart';

class DetallesRemisionDetallesController extends ChangeNotifier {
  DetallesRemisionDetallesController(
    this._validarFirmaRemision,
    this._enviarRecepcionRemision,
  ) {
    searchController.addListener(notifyListeners);
  }

  final ValidarFirmaRemisionUseCase _validarFirmaRemision;
  final EnviarRecepcionRemisionUseCase _enviarRecepcionRemision;
  final Map<String, String> _recibidoPorOp = {};
  String _observaciones = '';
  final TextEditingController searchController = TextEditingController();

  bool busy = false;
  String? errorMessage;

  String get observaciones => _observaciones;

  String recibidoDe(String op) => _recibidoPorOp[op] ?? '';

  // Fix: POST recepción tras la 1.ª firma; busy evita doble tap.
  Future<bool> enviarRecepcion({
    required String codigoRemision,
    required List<DetallesRemisionDetalles> detalles,
  }) async {
    if (busy) return false;
    busy = true;
    errorMessage = null;
    notifyListeners();
    try {
      await _enviarRecepcionRemision(
        codigoRemision: codigoRemision,
        detalles: detalles,
        recibidoPorOp: _recibidoPorOp,
      );
      return true;
    } on AppException catch (e, st) {
      AppLogger.instance.error(
        'Error enviando recepción',
        error: e,
        stackTrace: st,
        tag: 'Recepcion',
      );
      errorMessage = ErrorMapper.toUserMessage(e);
      return false;
    } catch (e, st) {
      AppLogger.instance.error(
        'Error inesperado enviando recepción',
        error: e,
        stackTrace: st,
        tag: 'Recepcion',
      );
      errorMessage = ErrorMapper.fromObject(e);
      return false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  int countBlankRecibido(List<DetallesRemisionDetalles> detalles) {
    var count = 0;
    for (final item in detalles) {
      if (recibidoDe(item.op).trim().isEmpty) {
        count++;
      }
    }
    return count;
  }

  // Fix: filtra en memoria; no altera la lista original ni la validación de firma.
  List<DetallesRemisionDetalles> articulosFiltrados(
    List<DetallesRemisionDetalles> detalles,
  ) {
    final query = searchController.text.trim().toLowerCase();
    if (query.isEmpty) return detalles;

    return detalles
        .where(
          (item) =>
              item.op.toLowerCase().contains(query) ||
              item.descripcion.toLowerCase().contains(query),
        )
        .toList();
  }

  void clearSearch() {
    searchController.clear();
  }

  void actualizarRecibido(String op, String value) {
    _recibidoPorOp[op] = value;
    notifyListeners();
  }

  void actualizarObservaciones(String value) {
    _observaciones = value;
    notifyListeners();
  }

  // Fix: rellenar todos los RECIBIDO con CANTIDAD; un solo notifyListeners al final.
  void fillAllRecibido(List<DetallesRemisionDetalles> detalles) {
    for (final item in detalles) {
      _recibidoPorOp[item.op] = item.cantidad.toString();
    }
    notifyListeners();
  }

  // Fix: limpiar RECIBIDO de los artículos dados sin tocar observaciones ni búsqueda.
  void clearAllRecibido(List<DetallesRemisionDetalles> detalles) {
    for (final item in detalles) {
      _recibidoPorOp[item.op] = '';
    }
    notifyListeners();
  }

  bool requiereObservacion(List<DetallesRemisionDetalles> detalles) {
    return _validarFirmaRemision.requiereObservacion(
      detalles: detalles,
      recibidoPorOp: _recibidoPorOp,
    );
  }

  RecibidoEstado estadoRecibido(String op, int cantidadEsperada) {
    return _validarFirmaRemision.evaluarRecibido(
      recibidoDe(op),
      cantidadEsperada,
    );
  }

  Color colorCantidadButton(String op, int cantidadEsperada) {
    return RecibidoEstadoColorUtils.colorDe(
      estadoRecibido(op, cantidadEsperada),
    );
  }

  bool activarFirma(List<DetallesRemisionDetalles> detalles) {
    return _validarFirmaRemision.puedeActivarFirma(
      detalles: detalles,
      recibidoPorOp: _recibidoPorOp,
      observaciones: observaciones,
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }
}
