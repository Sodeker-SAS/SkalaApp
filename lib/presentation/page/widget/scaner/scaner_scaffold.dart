import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:skala/presentation/utils/build_context_extension.dart';
import 'package:skala/presentation/controller/scaner_controller.dart';
import 'package:skala/presentation/page/widget/scaner/scaner_error_view.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/utils/accion_escaneo.dart';
import 'package:skala/presentation/widgets/scaner_overlay.dart';

class ScanerScaffold extends StatefulWidget {
  const ScanerScaffold({
    super.key,
    required this.controller,
    this.soloDevolverCodigo = false,
    this.accionPreseleccionada,
  });

  final ScanerController controller;
  final bool soloDevolverCodigo;
  final AccionEscaneo? accionPreseleccionada;

  @override
  State<ScanerScaffold> createState() => _ScanerScaffoldState();
}

class _ScanerScaffoldState extends State<ScanerScaffold> {
  ScanerController get _controller => widget.controller;
  Future<void> _handleBarcode(BarcodeCapture capture) async {
    _controller.tryCaptureBarcode(capture, (code) async {
      await _controller.scannerController.stop();
      if (!mounted) return;
      if (widget.soloDevolverCodigo) {
        context.pop(code);
        return;
      }
      await _controller.procesarCodigo(code);
    });
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      backgroundColor: Colors.black,
      body: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          return Stack(
            children: [
              MobileScanner(
                controller: _controller.scannerController,
                onDetect: _handleBarcode,
                errorBuilder: (context, error) => ScanerErrorView(
                  onRetry: () => _controller.restartCamera(),
                ),
              ),
              if (_controller.busy)
                const ColoredBox(
                  color: Color(0x66000000),
                  child: Center(child: CircularProgressIndicator()),
                ),
              const ScanerOverlay(),
              Positioned(
                top: topPadding + 20,
                left: 20,
                child: InkWell(
                  onTap: () => context.pop(),
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 4,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.close,
                          color: AppColors.textWhite,
                          size: 22 * context.fontScale,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Salir',
                          style: TextStyle(
                            fontSize: 16 * context.fontScale,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textWhite,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                top: topPadding + 80,
                left: 0,
                right: 0,
                child: Text(
                  'Escanear código',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 26 * context.fontScale,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textWhite,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
              Positioned(
                bottom: bottomPadding + 50,
                left: 0,
                right: 0,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: AppBorderRadius.circular,
                    ),
                    child: InkWell(
                      onTap: () => _controller.flashAlternado(),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.lightbulb,
                            size: 22 * context.fontScale,
                            color: _controller.flashActivado
                                ? AppColors
                                      .warning // encendida → destacada
                                : AppColors.textWhite, // apagada → neutra
                          ),
                          Text(
                            'Linterna',
                            style: TextStyle(
                              fontSize: 18 * context.fontScale,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textWhite,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
