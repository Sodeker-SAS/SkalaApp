// Fix: cada publicación queda asociada a una o más remisiones para filtrar por tab.
class PublicacionSeguimiento {
  const PublicacionSeguimiento({
    required this.id,
    required this.texto,
    required this.codigosRemision,
    required this.fecha,
  });

  final String id;
  final String texto;
  final List<String> codigosRemision;
  final DateTime fecha;

  bool perteneceARemision(String codigoRemision) {
    return codigosRemision.contains(codigoRemision);
  }
}
