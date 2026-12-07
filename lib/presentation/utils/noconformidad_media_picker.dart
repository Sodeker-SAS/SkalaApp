import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/presentation/page/widget/camara/camera_page.dart';
import 'package:skala/presentation/page/seguimiento_imagen_viewer_page.dart';

/// Fix: galería propia de NC; no depende de SeguimientoController.
Future<List<String>> pickNoconformidadImagenesDesdeGaleria() async {
  try {
    final picker = ImagePicker();
    final archivos = await picker.pickMultiImage(imageQuality: 85);
    return archivos
        .map((f) => f.path)
        .where((path) => path.isNotEmpty)
        .toList();
  } catch (e, st) {
    AppLogger.instance.error(
      'Error al elegir imágenes de la galería (NC)',
      error: e,
      stackTrace: st,
      tag: 'Noconformidades',
    );
    return const [];
  }
}

/// Fix: reutiliza la captura in-app compartida; la pantalla de registro NC es independiente.
Future<String?> pickNoconformidadFotoCamara(BuildContext context) {
  return openSeguimientoCamera(context);
}

/// Fix: zoom a pantalla completa como en seguimiento; NC no usa SeguimientoController.
Future<void> openNoconformidadImagenViewer(
  BuildContext context, {
  required List<String> rutas,
  int indiceInicial = 0,
}) {
  return openSeguimientoImagenViewer(
    context,
    rutas: rutas,
    indiceInicial: indiceInicial,
  );
}
