enum SeguimientoImageSource {
  gallery('galeria'),
  camera('foto');

  const SeguimientoImageSource(this.fileLabel);

  final String fileLabel;

  // Fix: publicaciones viejas o datos inválidos se tratan como galería.
  static SeguimientoImageSource fromName(String? name) {
    for (final source in values) {
      if (source.name == name) return source;
    }
    return SeguimientoImageSource.gallery;
  }
}
