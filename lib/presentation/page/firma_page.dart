import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:signature/signature.dart';
import 'package:skala/core/build_context_extension.dart';
import 'package:skala/presentation/controller/firma_controller.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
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
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text('FIRMA'),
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
              child: Stack(
                children: [
                  Signature(
                    controller: widget.controller.signatureController,
                    backgroundColor: Colors.grey[200]!,
                  ),
                  Positioned(
                    bottom: 40,
                    left: 40,
                    right: 40,
                    child: IgnorePointer(
                      child: Divider(color: Colors.grey[400], thickness: 2),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  SizedBox(
                    width: 150,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.danger,
                        foregroundColor: AppColors.text3,
                        shape: RoundedRectangleBorder(
                          borderRadius: AppBorderRadius.circular,
                        ),
                      ),
                      onPressed: () =>
                          widget.controller.signatureController.clear(),
                      child: Text(
                        'BORRAR',
                        style: TextStyle(
                          fontSize: 16 * context.fontScale,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 150,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.text3,
                        shape: RoundedRectangleBorder(
                          borderRadius: AppBorderRadius.circular,
                        ),
                      ),
                      onPressed: () => context.pop(),
                      child: Text(
                        'GUARDAR',
                        style: TextStyle(
                          fontSize: 16 * context.fontScale,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
