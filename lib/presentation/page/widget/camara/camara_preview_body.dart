import 'package:camera/camera.dart';
import 'package:material_ui/material_ui.dart';

// Refactor: auditoría 2026-09-28 (P3-11) — estado de la cámara (cargando,
// error o preview) fuera de camera_page.dart.
class CamaraPreviewBody extends StatelessWidget {
  const CamaraPreviewBody({
    super.key,
    required this.inicializando,
    required this.error,
    required this.controller,
  });

  final bool inicializando;
  final String? error;
  final CameraController? controller;

  @override
  Widget build(BuildContext context) {
    if (inicializando) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }
    final message = error;
    if (message != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 16),
          ),
        ),
      );
    }
    return _buildPreview();
  }

  Widget _buildPreview() {
    final controller = this.controller;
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
}
