import 'package:flutter/foundation.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:skala/application/etiquetas/buscar_etiqueta_por_codigo.dart';
import 'package:skala/application/piezas/buscar_pieza_escaneada.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/error/error_mapper.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domain/entities/etiqueta.dart';
import 'package:skala/domain/entities/pieza_obra.dart';

class ScanerController extends ChangeNotifier {
  ScanerController(this._buscarEtiqueta, this._findScannedPiece)
    : scannerController = MobileScannerController() {
    scannerController.addListener(_syncTorchState);
  }

  final BuscarEtiquetaPorCodigoUseCase _buscarEtiqueta;
  final BuscarPiezaEscaneadaUseCase _findScannedPiece;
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
  }

  void clearResultado() {
    etiquetaEncontrada = null;
    piezaEncontrada = null;
    pieceErrorMessage = null;
    errorMessage = null;
    notifyListeners();
  }

  void resetProcessing() => _isProcessing = false;

  @override
  void dispose() {
    scannerController.removeListener(_syncTorchState);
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
