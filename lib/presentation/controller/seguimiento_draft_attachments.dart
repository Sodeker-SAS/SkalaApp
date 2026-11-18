import 'package:skala/domain/entities/remision.dart';
import 'package:skala/domain/entities/seguimiento/seguimiento_image_source.dart';

// Refactor: auditoría 2026-09-28 (P3-11) — estado del borrador (fotos y
// remisiones adjuntas pendientes) fuera de SeguimientoController.
class SeguimientoDraftAttachments {
  // Fix: varias fotos pendientes; la cámara in-app agrega a la lista.
  final List<String> images = [];
  final List<Remision> remisiones = [];
  final Map<String, SeguimientoImageSource> _sourceByPath = {};

  void addImage(String path, SeguimientoImageSource source) {
    images.add(path);
    _sourceByPath[path] = source;
  }

  void removeImage(String path) {
    images.remove(path);
    _sourceByPath.remove(path);
  }

  void clearImages() {
    images.clear();
    _sourceByPath.clear();
  }

  List<SeguimientoImageSource> sourcesFor(List<String> paths) => [
    for (final path in paths)
      _sourceByPath[path] ?? SeguimientoImageSource.gallery,
  ];

  // Fix: permitir varias remisiones adjuntas; al entrar a cada una se ve el mismo post.
  bool addRemision(Remision remision) {
    final alreadyAdded = remisiones.any(
      (r) => r.codigoRemision == remision.codigoRemision,
    );
    if (alreadyAdded) return false;
    remisiones.add(remision);
    return true;
  }

  void removeRemision(Remision remision) {
    remisiones.removeWhere((r) => r.codigoRemision == remision.codigoRemision);
  }

  void clear() {
    remisiones.clear();
    clearImages();
  }
}
