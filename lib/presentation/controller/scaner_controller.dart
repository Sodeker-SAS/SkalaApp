import 'package:flutter/foundation.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:skala/application/etiquetas/buscar_etiqueta_por_codigo.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/error/error_mapper.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domian/entities/etiqueta.dart';
import 'package:skala/domian/entities/obra.dart';
import 'package:skala/domian/entities/remision.dart';
import 'package:skala/presentation/page/widget/detalles_remision/detalles_remision_page.dart';

class ScanerController extends ChangeNotifier {
  ScanerController(this._buscarEtiqueta)
    : scannerController = MobileScannerController() {
    scannerController.addListener(_syncTorchState);
  }

  final BuscarEtiquetaPorCodigoUseCase _buscarEtiqueta;
  final MobileScannerController scannerController;

  bool get isReady => scannerController.value.isInitialized;

  bool busy = false;
  String? errorMessage;
  // Fix: escáner consulta etiqueta API; navegación usa remisión + obra derivadas.
  DetalleRemisionRouteArgs? detalleEncontrado;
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
    detalleEncontrado = null;
    notifyListeners();

    try {
      final etiqueta = await _buscarEtiqueta(code);
      detalleEncontrado = _toRouteArgs(etiqueta);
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

  // Fix: puente etiqueta → args de /info_estructura (mismo destino que antes).
  DetalleRemisionRouteArgs _toRouteArgs(Etiqueta etiqueta) {
    return DetalleRemisionRouteArgs(
      remision: Remision(
        codigoRemision: etiqueta.consecutivoRemision,
        fechaRemision: DateTime.now(),
        estadoRemision: etiqueta.estado,
      ),
      obra: Obra(
        nombreobra: etiqueta.nombreObra,
        fechaCreacion: DateTime.fromMillisecondsSinceEpoch(0),
        direccion: '',
        referencia: etiqueta.consecutivoRadicado,
        estado: '',
      ),
    );
  }

  void clearResultado() {
    detalleEncontrado = null;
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
