import 'package:flutter/foundation.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:skala/application/remisiones/obtener_remision_por_codigo.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/error/error_mapper.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domian/entities/remision.dart';

class ScanerController extends ChangeNotifier {
  ScanerController(this._obtenerRemisionPorCodigo)
    : scannerController = MobileScannerController() {
    scannerController.addListener(_syncTorchState);
  }

  final ObtenerRemisionPorCodigoUseCase _obtenerRemisionPorCodigo;
  final MobileScannerController scannerController;

  ScanerController? _controller;

  ScanerController? get controller => _controller;

  bool get isReady => scannerController.value.isInitialized;

  bool busy = false;
  String? errorMessage;
  Remision? remisionEncontrada;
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

  // Refactor: la page no debe llamar al use case; el controller orquesta búsqueda y estado.
  Future<void> procesarCodigo(String code) async {
    busy = true;
    errorMessage = null;
    remisionEncontrada = null;
    notifyListeners();

    try {
      remisionEncontrada = await _obtenerRemisionPorCodigo(code);
      if (remisionEncontrada == null) {
        errorMessage = 'No se encontró una remisión con ese código';
      }
    } on AppException catch (e, st) {
      AppLogger.instance.error(
        'Error buscando remisión por código',
        error: e,
        stackTrace: st,
        tag: 'Scaner',
      );
      errorMessage = ErrorMapper.toUserMessage(e);
    } catch (e, st) {
      AppLogger.instance.error(
        'Error inesperado buscando remisión',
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

  void clearResultado() {
    remisionEncontrada = null;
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
      // flashActivado se actualiza en _syncTorchState cuando llegue el evento del plugin.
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
