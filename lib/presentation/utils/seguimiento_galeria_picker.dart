import 'package:image_picker/image_picker.dart';
import 'package:skala/core/logging/app_logger.dart';

/// Fix: galería del sistema → rutas locales; el sheet solo dispara y el controller adjunta.
Future<List<String>> pickSeguimientoImagenesDesdeGaleria() async {
  try {
    final picker = ImagePicker();
    // Fix: multi-select para acumular varias fotos en la misma novedad.
    final archivos = await picker.pickMultiImage(imageQuality: 85);
    return archivos
        .map((f) => f.path)
        .where((path) => path.isNotEmpty)
        .toList();
  } catch (e, st) {
    AppLogger.instance.error(
      'Error al elegir imágenes de la galería',
      error: e,
      stackTrace: st,
      tag: 'Seguimiento',
    );
    return const [];
  }
}
