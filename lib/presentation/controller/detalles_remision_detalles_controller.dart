import 'package:flutter/material.dart';
import 'package:skala/application/detalle_remision/enviar_recepcion_remision.dart';
import 'package:skala/application/detalle_remision/obtener_recepcion_local.dart';
import 'package:skala/application/detalle_remision/validar_firma_remision.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/error/error_mapper.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/core/text/display_text_normalizer.dart';
import 'package:skala/domian/entities/detalles_remision/detalles_remision_detalles.dart';
import 'package:skala/domian/entities/recepcion_registrada.dart';
import 'package:skala/domian/entities/recibido_estado.dart';
import 'package:skala/presentation/utils/recibido_estado_color_utils.dart';

class DetallesRemisionDetallesController extends ChangeNotifier {
  DetallesRemisionDetallesController(
    this._validarFirmaRemision,
    this._enviarRecepcionRemision,
    this._obtenerRecepcionLocal,
  ) {
    searchController.addListener(notifyListeners);
  }

  final ValidarFirmaRemisionUseCase _validarFirmaRemision;
  final EnviarRecepcionRemisionUseCase _enviarRecepcionRemision;
  final ObtenerRecepcionLocalUseCase _obtenerRecepcionLocal;
  final Map<String, String> _recibidoPorOp = {};
  String _observaciones = '';
  final TextEditingController searchController = TextEditingController();

  bool busy = false;
  String? errorMessage;

  // Fix: recepción ya guardada en local → no reeditar ni reenviar cantidades.
  bool _recepcionLocked = false;
  bool _hydrationDone = false;

  String get observaciones => _observaciones;

  bool get recepcionLocked => _recepcionLocked;

  bool get isHydrated => _hydrationDone;

  String recibidoDe(String op) => _recibidoPorOp[op] ?? '';

  // Fix: prioriza local offline; si no hay, siembra desde GET.
  Future<void> hydrate({
    required String codigoRemision,
    required List<DetallesRemisionDetalles> detalles,
    String? observacionEncabezado,
    required bool hasTransportadorFirma,
  }) async {
    if (_hydrationDone) return;

    try {
      final local = await _obtenerRecepcionLocal(codigoRemision);
      if (local != null && local.etiquetas.isNotEmpty) {
        _applyRecepcionRegistrada(local);
        _recepcionLocked = true;
        AppLogger.instance.info(
          'Recepción local cargada para $codigoRemision (locked)',
          tag: 'Recepcion',
        );
      } else {
        _seedFromApiDetalles(
          detalles: detalles,
          observacionEncabezado: observacionEncabezado,
          hasTransportadorFirma: hasTransportadorFirma,
        );
      }
    } on AppException catch (e, st) {
      AppLogger.instance.error(
        'Error leyendo recepción local',
        error: e,
        stackTrace: st,
        tag: 'Recepcion',
      );
      _seedFromApiDetalles(
        detalles: detalles,
        observacionEncabezado: observacionEncabezado,
        hasTransportadorFirma: hasTransportadorFirma,
      );
    } finally {
      _hydrationDone = true;
      notifyListeners();
    }
  }

  void _applyRecepcionRegistrada(RecepcionRegistrada registrada) {
    for (final etiqueta in registrada.etiquetas) {
      final op = normalizeDisplayText(etiqueta.codigoProducto);
      if (op.isEmpty) continue;
      _recibidoPorOp[op] = etiqueta.cantidadRecibida.toString();
    }
    if (registrada.observacion.trim().isNotEmpty) {
      _observaciones = registrada.observacion.trim();
    }
  }

  void _seedFromApiDetalles({
    required List<DetallesRemisionDetalles> detalles,
    String? observacionEncabezado,
    required bool hasTransportadorFirma,
  }) {
    for (final item in detalles) {
      final received = item.cantidadRecibida;
      if (received == null) continue;
      // Fix: 0 por defecto del API → vacío; con firma transportador mostrar 0.
      if (received == 0 && !hasTransportadorFirma) continue;
      _recibidoPorOp[item.op] = received.toString();
    }
    if (observacionEncabezado != null &&
        observacionEncabezado.trim().isNotEmpty &&
        _observaciones.trim().isEmpty) {
      _observaciones = observacionEncabezado.trim();
    }
  }

  // Fix: POST recepción tras la 1.ª firma; busy evita doble tap.
  Future<bool> enviarRecepcion({
    required String codigoRemision,
    required List<DetallesRemisionDetalles> detalles,
  }) async {
    // Fix: ya hay recepción local → no reenviar ni sobrescribir.
    if (_recepcionLocked) {
      AppLogger.instance.info(
        'Recepción ya locked; se omite reenvío de $codigoRemision',
        tag: 'Recepcion',
      );
      return true;
    }
    if (busy) return false;
    busy = true;
    errorMessage = null;
    notifyListeners();
    try {
      await _enviarRecepcionRemision(
        codigoRemision: codigoRemision,
        detalles: detalles,
        recibidoPorOp: _recibidoPorOp,
        observacion: _observaciones,
      );
      _recepcionLocked = true;
      AppLogger.instance.info(
        'Recepción guardada/enviada para $codigoRemision (locked)',
        tag: 'Recepcion',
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
    if (_recepcionLocked) return;
    _recibidoPorOp[op] = value;
    notifyListeners();
  }

  void actualizarObservaciones(String value) {
    if (_recepcionLocked) return;
    _observaciones = value;
    notifyListeners();
  }

  void fillAllRecibido(List<DetallesRemisionDetalles> detalles) {
    if (_recepcionLocked) return;
    for (final item in detalles) {
      _recibidoPorOp[item.op] = item.cantidad.toString();
    }
    notifyListeners();
  }

  void clearAllRecibido(List<DetallesRemisionDetalles> detalles) {
    if (_recepcionLocked) return;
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
