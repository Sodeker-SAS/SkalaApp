import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:signature/signature.dart';
import 'package:skala/presentation/utils/build_context_extension.dart';
import 'package:skala/core/di/app_composition.dart';
import 'package:skala/domain/entities/tipo_firma_remision.dart';
import 'package:skala/presentation/controller/firma_controller.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/widgets/app_alert_dialog.dart';
import 'package:skala/presentation/widgets/send_error_alert.dart';

// Refactor: scope inyecta use case vía DI; la page solo UI y navegación.
class FirmaScope extends StatefulWidget {
  const FirmaScope({
    super.key,
    required this.tipo,
    required this.codigoRemision,
    this.observacion = '',
  });

  final TipoFirmaRemision tipo;
  final String codigoRemision;
  // Fix: observación del tab DETALLES (instalador); viaja con firma_recibe_obra.
  final String observacion;

  @override
  State<FirmaScope> createState() => _FirmaScopeState();
}

class _FirmaScopeState extends State<FirmaScope> {
  late final FirmaController _controller = createFirmaController(
    tipo: widget.tipo,
    codigoRemision: widget.codigoRemision,
    observacion: widget.observacion,
  );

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

  FirmaController get _controller => widget.controller;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onControllerChanged);
    // Fix: aplicar landscape tras el primer frame; reduce parpadeo al entrar.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _bloquearOrientacionFirma();
    });
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerChanged);
    // Fix: red de seguridad si la ruta se destruye sin pasar por _salirFirma.
    SystemChrome.setPreferredOrientations(_orientacionesRestoApp);
    super.dispose();
  }

  // Fix: el error ya no se muestra aquí (SnackBar en cada notify); lo muestra
  // _onGuardar una sola vez con la alerta de envíos.
  void _onControllerChanged() {
    if (!mounted) return;
    setState(() {});
  }

  Future<void> _bloquearOrientacionFirma() {
    return SystemChrome.setPreferredOrientations(_orientacionesFirma);
  }

  Future<void> _restaurarOrientacionApp() {
    return SystemChrome.setPreferredOrientations(_orientacionesRestoApp);
  }

  // Fix: restaurar portrait y esperar antes del pop; evita mitad negra al volver a remisión.
  // resultado true = firma guardada en memoria de sesión (el caller la recarga y muestra).
  Future<void> _salirFirma({bool guardado = false}) async {
    await _restaurarOrientacionApp();
    if (!mounted) return;
    context.pop(guardado);
  }

  // Fix: si hay trazos en el canvas, confirmar antes de borrar y salir.
  Future<void> _onSalir() async {
    if (_controller.tieneTrazos) {
      final confirmado = await AppAlertDialog.showConfirmacion(
        context: context,
        titulo: '¿Salir sin guardar?',
        mensaje:
            'Tienes una firma sin guardar. Si sales, se borrará y perderás los cambios.',
        cancelarTexto: 'Cancelar',
        confirmarTexto: 'Salir',
        iconAsset: 'assets/icons/alerta.svg',
      );
      if (!mounted) return;
      if (confirmado != true) return;
      _controller.clear();
    }
    await _salirFirma();
  }

  Future<void> _onGuardar() async {
    final ok = await _controller.guardarFirma();
    if (!mounted) return;
    if (ok) {
      await _salirFirma(guardado: true);
      return;
    }
    // Fix: alerta con el motivo (p. ej. campo obligatorio que exige el backend).
    final error = _controller.errorMessage;
    if (error != null) {
      await SendErrorAlert.show(context, message: error);
    }
  }

  String _tituloPorTipo(TipoFirmaRemision tipo) {
    return switch (tipo) {
      TipoFirmaRemision.transportadoPor => 'FIRMA TRANSPORTADO',
      TipoFirmaRemision.recibidoPor => 'FIRMA RECIBIDO',
    };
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
          // Fix: título indica qué campo se está llenando (transportado vs recibido).
          title: Text(_tituloPorTipo(_controller.tipo)),
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.textWhite,
          centerTitle: true,
          leading: IconButton(
            onPressed: _controller.busy ? null : _onSalir,
            icon: Icon(Icons.arrow_back),
          ),
        ),
        body: Column(
          children: [
            Expanded(
              child: Stack(
                children: [
                  Signature(
                    controller: _controller.signatureController,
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
                  if (_controller.busy)
                    const ColoredBox(
                      color: Color(0x44FFFFFF),
                      child: Center(child: CircularProgressIndicator()),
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
                        foregroundColor: AppColors.textWhite,
                        shape: RoundedRectangleBorder(
                          borderRadius: AppBorderRadius.circular,
                        ),
                      ),
                      onPressed: _controller.busy
                          ? null
                          : () => _controller.clear(),
                      child: Text(
                        'Borrar',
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
                        foregroundColor: AppColors.textWhite,
                        shape: RoundedRectangleBorder(
                          borderRadius: AppBorderRadius.circular,
                        ),
                      ),
                      onPressed: _controller.busy ? null : _onGuardar,
                      child: Text(
                        'Guardar',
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

class FirmaRouteArgs {
  const FirmaRouteArgs({
    required this.tipo,
    required this.codigoRemision,
    this.observacion = '',
  });

  final TipoFirmaRemision tipo;
  final String codigoRemision;
  // Fix: observación del tab DETALLES (instalador); viaja con firma_recibe_obra.
  final String observacion;
}
