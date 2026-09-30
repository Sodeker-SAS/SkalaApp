import 'package:flutter/widgets.dart';
import 'package:skala/application/detalle_remision/enviar_recepcion_remision.dart';
import 'package:skala/application/detalle_remision/obtener_recepcion_local.dart';
import 'package:skala/application/detalle_remision/validar_firma_remision.dart';
import 'package:skala/application/noconformidades/enviar_noconformidad_recepcion.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/error/error_mapper.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domain/entities/detalles_remision/detalles_remision_detalles.dart';
import 'package:skala/domain/entities/recibido_estado.dart';
import 'package:skala/presentation/controller/detalles_recibido_seed.dart';

class DetallesRemisionDetallesController extends ChangeNotifier {
  DetallesRemisionDetallesController(
    this._validarFirmaRemision,
    this._enviarRecepcionRemision,
    this._obtenerRecepcionLocal,
    this._enviarNoconformidadRecepcion,
  ) {
    searchController.addListener(notifyListeners);
  }

  final ValidarFirmaRemisionUseCase _validarFirmaRemision;
  final EnviarRecepcionRemisionUseCase _enviarRecepcionRemision;
  final ObtenerRecepcionLocalUseCase _obtenerRecepcionLocal;
  final EnviarNoconformidadRecepcionUseCase _enviarNoconformidadRecepcion;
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
    required List<DetallesRemisionDetalles> detalles,
    String? observacionEncabezado,
    required bool hasRecibidoFirma,
  }) async {
    if (_hydrationDone) return;

    try {
      final local = await _obtenerRecepcionLocal(codigoRemision);
      final hasLocal = local != null && local.etiquetas.isNotEmpty;
      if (hasLocal && local.syncedAt == null) {
        final observacion = DetallesRecibidoSeed.applyRecepcion(
          _recibidoPorOp,
          local,
        );
        if (observacion != null) _observaciones = observacion;
        _recepcionLocked = true;
        AppLogger.instance.info(
          'Recepción local pendiente cargada para $codigoRemision (locked)',
          tag: 'Recepcion',
        );
      } else {
        _seedFromApiDetalles(
          detalles: detalles,
          observacionEncabezado: observacionEncabezado,
          hasRecibidoFirma: hasRecibidoFirma,
        );
        _recepcionLocked =
            hasLocal && DetallesRecibidoSeed.coversAllItems(local, detalles);
      }
    } on AppException catch (e, st) {
      _logError('Error leyendo recepción local', e, st);
      _seedFromApiDetalles(
        detalles: detalles,
        observacionEncabezado: observacionEncabezado,
        hasRecibidoFirma: hasRecibidoFirma,
      );
    } finally {
      _hydrationDone = true;
      notifyListeners();
    }
  }

  void _seedFromApiDetalles({
    required List<DetallesRemisionDetalles> detalles,
    String? observacionEncabezado,
    required bool hasRecibidoFirma,
  }) {
    DetallesRecibidoSeed.seedFromApi(
      _recibidoPorOp,
      detalles,
      hasRecibidoFirma: hasRecibidoFirma,
    );
    if (observacionEncabezado != null &&
        observacionEncabezado.trim().isNotEmpty &&
        _observaciones.trim().isEmpty) {
      _observaciones = observacionEncabezado.trim();
    }
  }

  // Fix: POST recepción tras la firma RECIBIDO POR del instalador; busy evita doble tap.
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
      // Fix: piezas con RECIBIDO distinto → NC con la observación y fotos;
      // solo tras una recepción nueva (no en el reintento locked).
      await _enviarNoconformidadRecepcion(
        codigoRemision: codigoRemision,
        detalles: detalles,
        recibidoPorOp: _recibidoPorOp,
        observacion: _observaciones,
        imagePaths: _imagePaths,
      );
      return true;
    } on AppException catch (e, st) {
      _logError('Error enviando recepción', e, st);
      errorMessage = ErrorMapper.toUserMessage(e);
      return false;
    } catch (e, st) {
      _logError('Error inesperado enviando recepción', e, st);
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
      if (recibidoDe(item.recepcionKey).trim().isEmpty) {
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

  void fillAllRecibido(List<DetallesRemisionDetalles> detalles) {
    if (_recepcionLocked) return;
    for (final item in detalles) {
      _recibidoPorOp[item.recepcionKey] = item.cantidad.toString();
    }
    notifyListeners();
  }

  void clearAllRecibido(List<DetallesRemisionDetalles> detalles) {
    if (_recepcionLocked) return;
    for (final item in detalles) {
      _recibidoPorOp[item.recepcionKey] = '';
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

  bool activarFirma(List<DetallesRemisionDetalles> detalles) {
    return _validarFirmaRemision.puedeActivarFirma(
      detalles: detalles,
      recibidoPorOp: _recibidoPorOp,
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
