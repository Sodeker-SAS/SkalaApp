import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:skala/presentation/controller/scaner_controller.dart';

class ScanerPage extends StatefulWidget {
  const ScanerPage({super.key});

  @override
  State<ScanerPage> createState() => _ScanerPageState();
}

class _ScanerPageState extends State<ScanerPage> {
  late final ScanerController _scanerController;

  @override
  void initState() {
    super.initState();
    _scanerController = ScanerController();
  }

  @override
  void dispose() {
    _scanerController.dispose();
    super.dispose();
  }

  void _handleBarcode(BarcodeCapture capture) {
    _scanerController.tryCaptureBarcode(capture, (code) async {
      await _scanerController.scannerController.stop();
      if (!mounted) return;
      context.pushReplacement('/info_estructura', extra: code);
      // En el futuro: context.pushReplacement('/resultado_escaneo', extra: code);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Escanear código')),
      body: MobileScanner(
        controller: _scanerController
            .scannerController, // ← aquí va el MobileScannerController
        onDetect: _handleBarcode,
      ),
    );
  }
}
