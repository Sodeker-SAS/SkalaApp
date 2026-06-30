import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:signature/signature.dart';
import 'package:skala/core/build_context_extension.dart';
import 'package:skala/presentation/controller/firma_controller.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/widgets/app_alert_dialog.dart';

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

  // Fix: al volver de firma, forzar portrait evita viewport corrupto en la pantalla anterior.
  static const _orientacionesRestoApp = [DeviceOrientation.portraitUp];

  @override
  void initState() {
    super.initState();
    // Fix: aplicar landscape tras el primer frame; reduce parpadeo al entrar.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _bloquearOrientacionFirma();
    });
  }

  @override
  void dispose() {
    // Fix: red de seguridad si la ruta se destruye sin pasar por _salirFirma.
    SystemChrome.setPreferredOrientations(_orientacionesRestoApp);
    super.dispose();
  }

  Future<void> _bloquearOrientacionFirma() {
    return SystemChrome.setPreferredOrientations(_orientacionesFirma);
  }

  Future<void> _restaurarOrientacionApp() {
    return SystemChrome.setPreferredOrientations(_orientacionesRestoApp);
  }

  // Fix: restaurar portrait y esperar antes del pop; evita mitad negra al volver a remisión.
  Future<void> _salirFirma() async {
    await _restaurarOrientacionApp();
    if (!mounted) return;
    context.pop();
  }

  // Fix: si hay trazos en el canvas, confirmar antes de borrar y salir.
  Future<void> _onSalir() async {
    final firma = widget.controller.signatureController;
    if (firma.isNotEmpty) {
      final confirmado = await AppAlertDialog.showConfirmacion(
        context: context,
        titulo: '¿Salir sin guardar?',
        mensaje:
            'Tienes una firma sin guardar. Si sales, se borrará y perderás los cambios.',
        cancelarTexto: 'CANCELAR',
        confirmarTexto: 'SALIR',
        iconAsset: 'assets/icons/alerta.svg',
      );
      if (!mounted) return;
      if (confirmado != true) return;
      firma.clear();
    }
    await _salirFirma();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        await _onSalir();
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text('FIRMA'),
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.text3,
          centerTitle: true,
          leading: IconButton(
            onPressed: _onSalir,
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
                      onPressed: _salirFirma,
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
