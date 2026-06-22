import 'package:mobile_scanner/mobile_scanner.dart';

class ScanerController {
  ScanerController() : scannerController = MobileScannerController();

  final MobileScannerController scannerController;
  bool _isProcessing = false;

  void dispose() {
    scannerController.dispose();
  }

  bool tryCaptureBarcode(
    BarcodeCapture capture,
    void Function(String code) onCodeDetected,
  ) {
    if (_isProcessing) return false;
    final code = capture.barcodes.firstOrNull?.rawValue;

    if (code == null) return false;

    _isProcessing = true;
    onCodeDetected(code);
    return true;
  }

  void resetProcessing() => _isProcessing = false;
}
