import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:skala/core/logging/app_logger.dart';

/// Fix: cámara embebida en Flutter; no usa la cámara del sistema (evita salir/reiniciar la app).
Future<String?> openSeguimientoCamera(BuildContext context) {
  return Navigator.of(context).push<String>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => const SeguimientoCameraPage(),
    ),
  );
}

class SeguimientoCameraPage extends StatefulWidget {
  const SeguimientoCameraPage({super.key});

  @override
  State<SeguimientoCameraPage> createState() => _SeguimientoCameraPageState();
}

class _SeguimientoCameraPageState extends State<SeguimientoCameraPage> {
  CameraController? _controller;
  List<CameraDescription> _cameras = const [];
  int _indiceCamara = 0;
  String? _error;
  bool _inicializando = true;
  bool _capturando = false;
  bool _cambiandoCamara = false;
  FlashMode _flashMode = FlashMode.off;

  @override
  void initState() {
    super.initState();
    // Fix: UI full-bleed como el mock; barras del sistema claras sobre el preview.
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    _inicializarCamara();
  }

  Future<void> _inicializarCamara({int? indice}) async {
    setState(() {
      _inicializando = true;
      _error = null;
    });

    try {
      if (_cameras.isEmpty) {
        _cameras = await availableCameras();
      }
      if (_cameras.isEmpty) {
        setState(() {
          _error = 'No hay cámara disponible en este dispositivo';
          _inicializando = false;
        });
        return;
      }

      final i = indice ??
          _cameras.indexWhere(
            (c) => c.lensDirection == CameraLensDirection.back,
          );
      _indiceCamara = i >= 0 ? i : 0;

      await _controller?.dispose();
      final controller = CameraController(
        _cameras[_indiceCamara],
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );
      await controller.initialize();
      await controller.setFlashMode(_flashMode);

      if (!mounted) {
        await controller.dispose();
        return;
      }

      setState(() {
        _controller = controller;
        _inicializando = false;
      });
    } catch (e, st) {
      AppLogger.instance.error(
        'No se pudo inicializar la cámara in-app',
        error: e,
        stackTrace: st,
        tag: 'SeguimientoCamera',
      );
      if (!mounted) return;
      setState(() {
        _error = 'No se pudo abrir la cámara. Revisa los permisos.';
        _inicializando = false;
      });
    }
  }

  Future<void> _alternarFlash() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;

    final siguiente = _flashMode == FlashMode.off
        ? FlashMode.torch
        : FlashMode.off;
    try {
      await controller.setFlashMode(siguiente);
      setState(() => _flashMode = siguiente);
    } catch (e, st) {
      AppLogger.instance.error(
        'No se pudo cambiar el flash',
        error: e,
        stackTrace: st,
        tag: 'SeguimientoCamera',
      );
    }
  }

  Future<void> _cambiarCamara() async {
    if (_cameras.length < 2 || _cambiandoCamara) return;
    setState(() => _cambiandoCamara = true);
    try {
      final siguiente = (_indiceCamara + 1) % _cameras.length;
      await _inicializarCamara(indice: siguiente);
    } finally {
      if (mounted) setState(() => _cambiandoCamara = false);
    }
  }

  Future<void> _capturar() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized || _capturando) {
      return;
    }

    setState(() => _capturando = true);
    try {
      final file = await controller.takePicture();
      if (!mounted) return;
      Navigator.of(context).pop(file.path);
    } catch (e, st) {
      AppLogger.instance.error(
        'Error al capturar foto in-app',
        error: e,
        stackTrace: st,
        tag: 'SeguimientoCamera',
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo tomar la foto')),
      );
    } finally {
      if (mounted) setState(() => _capturando = false);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Widget _buildPreview() {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      return const SizedBox.expand(child: ColoredBox(color: Colors.black));
    }

    // Fix: preview a pantalla completa (cover), como el mock de referencia.
    return SizedBox.expand(
      child: FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(
          width: controller.value.previewSize?.height ?? 1,
          height: controller.value.previewSize?.width ?? 1,
          child: CameraPreview(controller),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.paddingOf(context).top;
    final bottomPad = MediaQuery.paddingOf(context).bottom;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          fit: StackFit.expand,
          children: [
            if (_inicializando)
              const Center(
                child: CircularProgressIndicator(color: Colors.white),
              )
            else if (_error != null)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    _error!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
              )
            else
              _buildPreview(),

            // Fix: UI del mock — X superior izquierda + flash / shutter / flip abajo.
            Positioned(
              top: topPad + 12,
              left: 16,
              child: _CirculoControl(
                onTap: () => Navigator.of(context).pop(),
                child: const Icon(Icons.close, color: Colors.black87, size: 22),
              ),
            ),

            Positioned(
              left: 0,
              right: 0,
              bottom: bottomPad + 28,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _CirculoControl(
                    size: 52,
                    onTap: _alternarFlash,
                    child: Icon(
                      _flashMode == FlashMode.off
                          ? Icons.flash_off_rounded
                          : Icons.flash_on_rounded,
                      color: Colors.black87,
                      size: 24,
                    ),
                  ),
                  _ShutterButton(
                    cargando: _capturando,
                    onTap: _capturando ? null : _capturar,
                  ),
                  _CirculoControl(
                    size: 52,
                    onTap: _cambiandoCamara ? null : _cambiarCamara,
                    child: _cambiandoCamara
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(
                            Icons.cameraswitch_rounded,
                            color: Colors.black87,
                            size: 24,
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

class _CirculoControl extends StatelessWidget {
  const _CirculoControl({
    required this.child,
    required this.onTap,
    this.size = 44,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.55),
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: size,
          height: size,
          child: Center(child: child),
        ),
      ),
    );
  }
}

class _ShutterButton extends StatelessWidget {
  const _ShutterButton({required this.onTap, required this.cargando});

  final VoidCallback? onTap;
  final bool cargando;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 78,
        height: 78,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 4),
          color: Colors.transparent,
        ),
        padding: const EdgeInsets.all(4),
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: cargando ? Colors.white54 : Colors.white,
          ),
          child: cargando
              ? const Padding(
                  padding: EdgeInsets.all(18),
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.black54,
                  ),
                )
              : null,
        ),
      ),
    );
  }
}
