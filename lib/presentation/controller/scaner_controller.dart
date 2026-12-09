import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:skala/application/etiquetas/buscar_etiqueta_por_codigo.dart';
import 'package:skala/application/piezas/buscar_pieza_escaneada.dart';
import 'package:skala/application/piezas/pieza_recibida_localmente.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/error/error_mapper.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domain/entities/etiqueta.dart';
import 'package:skala/domain/entities/pieza_obra.dart';

class ScanerController extends ChangeNotifier {
  ScanerController(
    this._buscarEtiqueta,
    this._findScannedPiece,
    this._isPieceReceivedLocally,
  ) : scannerController = MobileScannerController() {
    scannerController.addListener(_syncTorchState);
  }

  final BuscarEtiquetaPorCodigoUseCase _buscarEtiqueta;
  final BuscarPiezaEscaneadaUseCase _findScannedPiece;
  final PiezaRecibidaLocalmenteUseCase _isPieceReceivedLocally;
  final MobileScannerController scannerController;

  bool get isReady => scannerController.value.isInitialized;

  bool busy = false;
  String? errorMessage;
  // Fix: la page decide entre Recibir/Instalar con la etiqueta cruda (ya no navega directo al detalle).
  Etiqueta? etiquetaEncontrada;
  // Fix: pieza de /api/v1/piezas (OP + pieza de la etiqueta); si falla,
  // `pieceErrorMessage` explica por qué y solo bloquea "Recibir".
  PiezaObra? piezaEncontrada;
  String? pieceErrorMessage;
  // Fix: recibido guardado en local (pendiente de firma) → no recibir otra vez.
  bool piezaRecibidaLocal = false;
  bool _isProcessing = false;

  bool tryCaptureBarcode(
    BarcodeCapture capture,
    void Function(String code) onCodeDetected,
  ) {
    if (_isProcessing || busy) return false;
    final code = capture.barcodes.firstOrNull?.rawValue;
    if (code == null) return false;

    _isProcessing = true;
    onCodeDetected(code);
    return true;
  }

  Future<void> procesarCodigo(String code) async {
    busy = true;
    errorMessage = null;
    etiquetaEncontrada = null;
    piezaEncontrada = null;
    pieceErrorMessage = null;
    piezaRecibidaLocal = false;
    notifyListeners();

    try {
      final etiqueta = await _buscarEtiqueta(code);
      await _loadPiece(etiqueta);
      etiquetaEncontrada = etiqueta;
      AppLogger.instance.info(
        'Etiqueta OK; remision=${etiqueta.consecutivoRemision} '
        'obra=${etiqueta.nombreObra}',
        tag: 'Scaner',
      );
    } on AppException catch (e, st) {
      AppLogger.instance.error(
        'Error buscando etiqueta por código',
        error: e,
        stackTrace: st,
        tag: 'Scaner',
      );
      errorMessage = ErrorMapper.toUserMessage(e);
    } catch (e, st) {
      AppLogger.instance.error(
        'Error inesperado buscando etiqueta',
        error: e,
        stackTrace: st,
        tag: 'Scaner',
      );
      errorMessage = ErrorMapper.fromObject(e);
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> _loadPiece(Etiqueta etiqueta) async {
    try {
      piezaEncontrada = await _findScannedPiece(etiqueta);
    } on AppException catch (e, st) {
      AppLogger.instance.error(
        'Error consultando la pieza escaneada',
        error: e,
        stackTrace: st,
        tag: 'Scaner',
      );
      pieceErrorMessage = ErrorMapper.toUserMessage(e);
    }
    final piece = piezaEncontrada;
    if (piece != null) await _loadLocalReception(etiqueta, piece);
  }

  // Fix: si falla la lectura local se registra y se sigue como antes.
  Future<void> _loadLocalReception(Etiqueta etiqueta, PiezaObra piece) async {
    try {
      piezaRecibidaLocal = await _isPieceReceivedLocally(
        codigoRemision: etiqueta.consecutivoRemision,
        piece: piece,
      );
    } on AppException catch (e, st) {
      AppLogger.instance.error(
        'Error leyendo recepción local de la pieza escaneada',
        error: e,
        stackTrace: st,
        tag: 'Scaner',
      );
    }
  }

  void clearResultado() {
    etiquetaEncontrada = null;
    piezaEncontrada = null;
    piezaRecibidaLocal = false;
    pieceErrorMessage = null;
    errorMessage = null;
    notifyListeners();
  }

  void resetProcessing() => _isProcessing = false;

  bool _isRestartingCamera = false;

  // Fix: reiniciar la cámara de forma serializada (stop → start esperados);
  // los start() sueltos competían con un stop() en curso y ML Kit fallaba
  // con "Attempt to invoke virtual method ... on a null object reference".
  Future<void> restartCamera() async {
    if (_isRestartingCamera) return;
    _isRestartingCamera = true;
    try {
      await scannerController.stop();
      await scannerController.start();
    } on MobileScannerException catch (e, st) {
      AppLogger.instance.error(
        'No se pudo reiniciar la cámara',
        error: e,
        stackTrace: st,
        tag: 'Scaner',
      );
    } finally {
      _isRestartingCamera = false;
    }
  }

  @override
  void dispose() {
    scannerController.removeListener(_syncTorchState);
    // Fix: liberar la cámara; el controller la crea y es su dueño.
    unawaited(scannerController.dispose());
    super.dispose();
  }

  bool flashActivado = false;

  Future<void> flashAlternado() async {
    if (!isReady || !scannerController.value.isRunning) return;

    try {
      await scannerController.toggleTorch();
    } on MobileScannerException catch (e, st) {
      AppLogger.instance.error(
        'No se pudo alternar linterna',
        error: e,
        stackTrace: st,
        tag: 'Scaner',
      );
    }
  }

  void _syncTorchState() {
    final encendido = scannerController.value.torchState == TorchState.on;
    if (flashActivado == encendido) return;
    flashActivado = encendido;
    notifyListeners();
  }
}
