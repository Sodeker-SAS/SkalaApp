import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:signature/signature.dart';
import 'package:skala/presentation/controller/firma_controller.dart';
import 'package:skala/presentation/theme/app_color.dart';

// Refactor: scope conserva el controller; la ruta no instancia FirmaPage sin dependencias.
class FirmaScope extends StatefulWidget {
  const FirmaScope({super.key});

  @override
  State<FirmaScope> createState() => _FirmaScopeState();
}

class _FirmaScopeState extends State<FirmaScope> {
  late final FirmaController _controller = FirmaController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FirmaPage(controller: _controller);
  }
}

class FirmaPage extends StatefulWidget {
  const FirmaPage({super.key, required this.controller});
  final FirmaController controller;
  @override
  State<FirmaPage> createState() => _FirmaPageState();
}

class _FirmaPageState extends State<FirmaPage> {
  static const _orientacionesFirma = [
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ];

  static const _orientacionesRestoApp = [
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ];

  @override
  void initState() {
    super.initState();
    // Fix: firma en horizontal; al salir dispose restaura portrait del resto de la app.
    SystemChrome.setPreferredOrientations(_orientacionesFirma);
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations(_orientacionesRestoApp);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text('Firma'),
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.text3,
          centerTitle: true,
          leading: IconButton(
            onPressed: () => Navigator.pop(context),
            icon: Icon(Icons.arrow_back),
          ),
        ),
        body: Column(
          children: [
            Expanded(
              child: Signature(
                controller: widget.controller.signatureController,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
