import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:skala/core/build_context_extension.dart';
import 'package:skala/core/di/app_composition.dart';
import 'package:skala/domain/entities/etiqueta.dart';
import 'package:skala/presentation/controller/scaner_controller.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/utils/accion_escaneo.dart';
import 'package:skala/presentation/utils/etiqueta_estructura_mapper.dart';
import 'package:skala/presentation/widgets/opciones_escaneo_sheet.dart';
import 'package:skala/presentation/widgets/scaner_overlay.dart';
import 'package:flutter/services.dart';

// Refactor: scope conserva el controller; la ruta no instancia use cases (mismo patrón que listados).
class ScanerScope extends StatefulWidget {
  const ScanerScope({
    super.key,
    this.soloDevolverCodigo = false,
    this.accionPreseleccionada,
  });

  // Fix: NC solo necesita el código; remisiones siguen buscando Remision.
  final bool soloDevolverCodigo;
  // Fix: elegida en el menú antes de abrir la cámara; null = preguntar tras leer el QR.
  final AccionEscaneo? accionPreseleccionada;

  @override
  State<ScanerScope> createState() => _ScanerScopeState();
}

class _ScanerScopeState extends State<ScanerScope> {
  late final ScanerController _controller = createScanerController();

  static const _orientacionesEscanner = [DeviceOrientation.portraitUp];

  static const _orientacionesRestoApp = [
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ];

  @override
  void initState() {
    super.initState();
    // Fix: solo portrait en escáner; evita que cámara y overlay roten en horizontal.
    SystemChrome.setPreferredOrientations(_orientacionesEscanner);
  }

  @override
  void dispose() {
    // Fix: al salir del escáner, restaurar orientaciones del resto de la app.
    SystemChrome.setPreferredOrientations(_orientacionesRestoApp);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScanerPage(
      controller: _controller,
      soloDevolverCodigo: widget.soloDevolverCodigo,
      accionPreseleccionada: widget.accionPreseleccionada,
    );
  }
}

class ScanerPage extends StatefulWidget {
  const ScanerPage({
    super.key,
    required this.controller,
    this.soloDevolverCodigo = false,
    this.accionPreseleccionada,
  });

  final ScanerController controller;
  final bool soloDevolverCodigo;
  final AccionEscaneo? accionPreseleccionada;

  @override
  State<ScanerPage> createState() => _ScanerPageState();
}

class _ScanerPageState extends State<ScanerPage> {
  ScanerController get _controller => widget.controller;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onControllerChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerChanged);
    super.dispose();
  }

  void _onControllerChanged() {
    if (!mounted) return;

    // Fix: en modo NC no esperamos remisión; el pop ya ocurrió al escanear.
    if (widget.soloDevolverCodigo) return;

    if (_controller.errorMessage != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_controller.errorMessage!)));
      _controller.clearResultado();
      _controller.resetProcessing();
      _controller.scannerController.start();
      return;
    }

    final etiqueta = _controller.etiquetaEncontrada;
    if (etiqueta != null) {
      _controller.clearResultado();
      _controller.resetProcessing();
      final accion = widget.accionPreseleccionada;
      if (accion != null) {
        // Fix: la acción ya se eligió en el menú antes de abrir la cámara.
        _navegarSegunAccion(accion == AccionEscaneo.recibir, etiqueta);
      } else {
        unawaited(_mostrarOpciones(etiqueta));
      }
    }
  }

  Future<void> _mostrarOpciones(Etiqueta etiqueta) async {
    final recibir = await showModalBottomSheet<bool>(
      context: context,
      isDismissible: false,
      enableDrag: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => OpcionesEscaneoSheet(
        onRecibir: () => Navigator.of(sheetContext).pop(true),
        onInstalar: () => Navigator.of(sheetContext).pop(false),
      ),
    );
    if (!mounted) return;

    if (recibir == null) {
      // Fix: diálogo cerrado sin elegir; seguir escaneando en la misma pantalla.
      _controller.scannerController.start();
      return;
    }

    _navegarSegunAccion(recibir, etiqueta);
  }

  void _navegarSegunAccion(bool recibir, Etiqueta etiqueta) {
    if (recibir) {
      context.pushReplacement('/recibir_etiqueta', extra: etiqueta);
    } else {
      context.pushReplacement(
        '/instalar',
        extra: estructuraDesdeEtiqueta(etiqueta),
      );
    }
  }

  Future<void> _handleBarcode(BarcodeCapture capture) async {
    _controller.tryCaptureBarcode(capture, (code) async {
      await _controller.scannerController.stop();
      if (!mounted) return;

      // Fix: NC pide el raw del QR; no mezclar con búsqueda de remisión.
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
              ),
              if (_controller.busy)
                const ColoredBox(
                  color: Color(0x66000000),
                  child: Center(child: CircularProgressIndicator()),
                ),
              // Refactor: overlay con agujero central; fuera oscuro, dentro sigue viéndose la cámara.
              const ScanerOverlay(),
              // Refactor: cabecera tipo escáner QR (X Salir + título); sin logo ni linterna por ahora.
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
