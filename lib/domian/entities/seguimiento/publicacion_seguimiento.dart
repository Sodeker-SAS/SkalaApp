// Fix: cada publicación queda asociada a una o más remisiones para filtrar por tab.
class PublicacionSeguimiento {
  const PublicacionSeguimiento({
    required this.id,
    required this.texto,
    required this.codigosRemision,
    required this.fecha,
    this.rutasImagen = const [],
  });

  final String id;
  final String texto;
  final List<String> codigosRemision;
  final DateTime fecha;
  // Fix: varias fotos por publicación (grilla 2x2 + overlay +N).
  final List<String> rutasImagen;

  bool perteneceARemision(String codigoRemision) {
    return codigosRemision.contains(codigoRemision);
  }

  bool get tieneImagenes => rutasImagen.isNotEmpty;
}
