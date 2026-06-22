import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:skala/aplication/remisiones/obtener_remision_por_codigo.dart';
import 'package:skala/presentation/controller/scaner_controller.dart';

class ScanerPage extends StatefulWidget {
  const ScanerPage({super.key, required this.obtenerRemisionPorCodigo});

  final ObtenerRemisionPorCodigoUseCase obtenerRemisionPorCodigo;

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

  Future<void> _handleBarcode(BarcodeCapture capture) async {
    _scanerController.tryCaptureBarcode(capture, (code) async {
      await _scanerController.scannerController.stop();
      if (!mounted) return;

      // Fix: info_estructura espera Remision, no el String crudo del QR.
      final remision = await widget.obtenerRemisionPorCodigo(code);
      if (!mounted) return;

      if (remision == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No se encontró una remisión con ese código'),
          ),
        );
        _scanerController.resetProcessing();
        await _scanerController.scannerController.start();
        return;
      }

      context.pushReplacement('/info_estructura', extra: remision);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Escanear código')),
      body: MobileScanner(
        controller: _scanerController.scannerController,
        onDetect: _handleBarcode,
      ),
    );
  }
}
