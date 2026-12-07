import 'package:camera/camera.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/presentation/page/widget/camara/camara_bottom_controls.dart';
import 'package:skala/presentation/page/widget/camara/camara_cinculo_conrtol.dart';
import 'package:skala/presentation/page/widget/camara/camara_preview_body.dart';
import 'package:skala/presentation/widgets/status_overlay_visibility.dart';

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
    // Fix: sin píldora wifi + campana sobre el preview de la cámara.
    StatusOverlayVisibility.instance.requestHide();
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

      final i =
          indice ??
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
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('No se pudo tomar la foto')));
    } finally {
      if (mounted) setState(() => _capturando = false);
    }
  }

  @override
  void dispose() {
    StatusOverlayVisibility.instance.releaseHide();
    _controller?.dispose();
    super.dispose();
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
            CamaraPreviewBody(
              inicializando: _inicializando,
              error: _error,
              controller: _controller,
            ),

            // Fix: UI del mock — X superior izquierda + flash / shutter / flip abajo.
            Positioned(
              top: topPad + 12,
              left: 16,
              child: CamaraCinculoConrtol(
                onTap: () => Navigator.of(context).pop(),
                child: const Icon(Icons.close, color: Colors.black87, size: 22),
              ),
            ),

            Positioned(
              left: 0,
              right: 0,
              bottom: bottomPad + 28,
              child: CamaraBottomControls(
                flashOn: _flashMode != FlashMode.off,
                capturando: _capturando,
                cambiandoCamara: _cambiandoCamara,
                onToggleFlash: _alternarFlash,
                onCapture: _capturar,
                onSwitchCamera: _cambiarCamara,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
