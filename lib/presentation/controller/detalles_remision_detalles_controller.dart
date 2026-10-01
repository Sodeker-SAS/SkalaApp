import 'package:flutter/widgets.dart';
import 'package:skala/application/detalle_remision/obtener_recepcion_local.dart';
import 'package:skala/application/detalle_remision/recepcion_en_cola.dart';
import 'package:skala/application/detalle_remision/validar_firma_remision.dart';
import 'package:skala/application/noconformidades/enviar_noconformidad_recepcion.dart';
import 'package:skala/application/piezas/enviar_recibe_obra.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/error/error_mapper.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domain/entities/pieza_obra.dart';
import 'package:skala/domain/entities/recibido_estado.dart';
import 'package:skala/presentation/controller/detalles_recibido_seed.dart';

class DetallesRemisionDetallesController extends ChangeNotifier {
  DetallesRemisionDetallesController(
    this._validarFirmaRemision,
    this._enviarRecibeObra,
    this._obtenerRecepcionLocal,
    this._enviarNoconformidadRecepcion,
    this._recepcionEnCola,
  ) {
    searchController.addListener(notifyListeners);
  }

  final ValidarFirmaRemisionUseCase _validarFirmaRemision;
  // Fix: recepción por pieza (POST /piezas/recibe-obra); ya no envía cantidades.
  final EnviarRecibeObraUseCase _enviarRecibeObra;
  final ObtenerRecepcionLocalUseCase _obtenerRecepcionLocal;
  final EnviarNoconformidadRecepcionUseCase _enviarNoconformidadRecepcion;
  final RecepcionEnColaUseCase _recepcionEnCola;
  final Map<String, String> _recibidoPorOp = {};
  String _observaciones = '';
  // Fix: fotos tomadas desde el botón de cámara de observaciones.
  final List<String> _imagePaths = [];
  final TextEditingController searchController = TextEditingController();

  bool busy = false;
  String? errorMessage;

  // Fix: recepción ya guardada en local → no reeditar ni reenviar cantidades.
  bool _recepcionLocked = false;
  bool _hydrationDone = false;

  String get observaciones => _observaciones;

  List<String> get imagePaths => List.unmodifiable(_imagePaths);

  bool get recepcionLocked => _recepcionLocked;

  bool get isHydrated => _hydrationDone;

  String recibidoDe(String op) => _recibidoPorOp[op] ?? '';

  // Fix: local solo si aún no se sincronizó (offline); si ya llegó al backend
  // (p. ej. recepción desde la ventana de recibir), siembra desde el endpoint.
  Future<void> hydrate({
    required String codigoRemision,
    required List<PiezaObra> pieces,
    String? observacionEncabezado,
    required bool hasRecibidoFirma,
  }) async {
    if (_hydrationDone) return;

    var resend = false;
    try {
      final local = await _obtenerRecepcionLocal(codigoRemision);
      final hasLocal = local != null && local.etiquetas.isNotEmpty;
      if (hasLocal && local.syncedAt == null) {
        // Fix: piezas recibidas por escáner (parcial) se muestran, pero solo
        // se bloquea si la recepción local cubre todas las piezas.
        _seedFromApi(
          pieces: pieces,
          observacionEncabezado: observacionEncabezado,
          hasRecibidoFirma: hasRecibidoFirma,
        );
        final observacion = DetallesRecibidoSeed.applyRecepcion(
          _recibidoPorOp,
          local,
        );
        if (observacion != null) _observaciones = observacion;
        // Fix: con firma y fuera de la cola, la recepción fue rechazada antes
        // de encolar todo rechazo → se reenvía sola (sin botón) y se bloquea.
        final coversAll = DetallesRecibidoSeed.coversAllPieces(local, pieces);
        final queued = coversAll && await _recepcionEnCola(codigoRemision);
        _recepcionLocked = queued;
        resend = coversAll && !queued && hasRecibidoFirma;
        AppLogger.instance.info(
          'Recepción local pendiente cargada para $codigoRemision '
          '(locked=$_recepcionLocked, resend=$resend)',
          tag: 'Recepcion',
        );
      } else {
        _seedFromApi(
          pieces: pieces,
          observacionEncabezado: observacionEncabezado,
          hasRecibidoFirma: hasRecibidoFirma,
        );
        _recepcionLocked =
            hasLocal && DetallesRecibidoSeed.coversAllPieces(local, pieces);
      }
    } on AppException catch (e, st) {
      _logError('Error leyendo recepción local', e, st);
      _seedFromApi(
        pieces: pieces,
        observacionEncabezado: observacionEncabezado,
        hasRecibidoFirma: hasRecibidoFirma,
      );
    } finally {
      _hydrationDone = true;
      notifyListeners();
    }
    if (resend) {
      await enviarRecepcion(codigoRemision: codigoRemision, pieces: pieces);
    }
  }

  void _seedFromApi({
    required List<PiezaObra> pieces,
    String? observacionEncabezado,
    required bool hasRecibidoFirma,
  }) {
    DetallesRecibidoSeed.seedFromPieces(
      _recibidoPorOp,
      pieces,
      hasRecibidoFirma: hasRecibidoFirma,
    );
    if (observacionEncabezado != null &&
        observacionEncabezado.trim().isNotEmpty &&
        _observaciones.trim().isEmpty) {
      _observaciones = observacionEncabezado.trim();
    }
  }

  // Fix: POST recibe-obra tras la firma RECIBIDO POR del instalador; busy evita doble tap.
  Future<bool> enviarRecepcion({
    required String codigoRemision,
    required List<PiezaObra> pieces,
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
      await _enviarRecibeObra(
        codigoRemision: codigoRemision,
        pieces: pieces,
        receivedByPiece: _recibidoPorOp,
        observacion: _observaciones,
      );
      _recepcionLocked = true;
      AppLogger.instance.info(
        'Recepción guardada/enviada para $codigoRemision (locked)',
        tag: 'Recepcion',
      );
    } catch (e, st) {
      _logError('Error enviando recepción', e, st);
      errorMessage = e is AppException
          ? ErrorMapper.toUserMessage(e)
          : ErrorMapper.fromObject(e);
      busy = false;
      notifyListeners();
      return false;
    }
    // Fix: la NC va aparte; un fallo suyo ya no se reporta como fallo de la
    // recepción (que sí quedó guardada/enviada).
    await _enviarNcRecepcion(codigoRemision, pieces);
    return true;
  }

  // Fix: piezas con RECIBIDO distinto → NC con la observación y fotos;
  // solo tras una recepción nueva (no en el reintento locked).
  Future<void> _enviarNcRecepcion(
    String codigoRemision,
    List<PiezaObra> pieces,
  ) async {
    try {
      final failures = await _enviarNoconformidadRecepcion(
        codigoRemision: codigoRemision,
        pieces: pieces,
        recibidoPorOp: _recibidoPorOp,
        observacion: _observaciones,
        imagePaths: _imagePaths,
      );
      if (failures.isNotEmpty) {
        errorMessage =
            'Recepción guardada, pero la no conformidad no se envió:\n'
            '${failures.join('\n')}';
      }
    } catch (e, st) {
      _logError('Error enviando no conformidad de recepción', e, st);
      errorMessage =
          'Recepción guardada, pero la no conformidad no se envió: '
          '${ErrorMapper.fromObject(e)}';
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  // Fix: RECIBIDO pendiente por clave (OP + pieza) para el badge del tab Detalles.
  int countBlankRecibidoKeys(Iterable<String> keys) =>
      keys.where((key) => recibidoDe(key).trim().isEmpty).length;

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

  void agregarFoto(String path) {
    if (_recepcionLocked) return;
    _imagePaths.add(path);
    notifyListeners();
  }

  void quitarFoto(int index) {
    if (_recepcionLocked) return;
    _imagePaths.removeAt(index);
    notifyListeners();
  }

  void fillAllRecibido(List<PiezaObra> pieces) {
    if (_recepcionLocked) return;
    // Fix: cada pieza espera 1 (llegó).
    for (final piece in pieces) {
      _recibidoPorOp[piece.receptionKey] = '1';
    }
    notifyListeners();
  }

  void clearAllRecibido(List<PiezaObra> pieces) {
    if (_recepcionLocked) return;
    for (final piece in pieces) {
      _recibidoPorOp[piece.receptionKey] = '';
    }
    notifyListeners();
  }

  bool requiereObservacion(List<PiezaObra> pieces) {
    return _validarFirmaRemision.requiereObservacionPorPieza(
      pieces: pieces,
      receivedByPiece: _recibidoPorOp,
    );
  }

  RecibidoEstado estadoRecibido(String op, int cantidadEsperada) {
    return _validarFirmaRemision.evaluarRecibido(
      recibidoDe(op),
      cantidadEsperada,
    );
  }

  bool activarFirma(List<PiezaObra> pieces) {
    return _validarFirmaRemision.puedeActivarFirmaPorPieza(
      pieces: pieces,
      receivedByPiece: _recibidoPorOp,
      observaciones: observaciones,
    );
  }

  // Refactor: P3-11 — un solo punto de log de errores del controller.
  void _logError(String message, Object error, StackTrace stackTrace) {
    AppLogger.instance.error(
      message,
      error: error,
      stackTrace: stackTrace,
      tag: 'Recepcion',
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }
}
