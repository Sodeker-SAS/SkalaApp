import 'package:skala/domian/entities/seguimiento/publicacion_seguimiento.dart';

// Fix: store en memoria compartido para que el tab Detalles vea lo publicado en standalone.
class SeguimientoMemoryDatasource {
  final List<PublicacionSeguimiento> _publicaciones = [];

  Future<List<PublicacionSeguimiento>> fetchPublicaciones() async {
    return List.unmodifiable(_publicaciones);
  }

  Future<List<PublicacionSeguimiento>> fetchPublicacionesPorRemision(
    String codigoRemision,
  ) async {
    return List.unmodifiable(
      _publicaciones
          .where((p) => p.perteneceARemision(codigoRemision))
          .toList(),
    );
  }

  Future<PublicacionSeguimiento> guardarPublicacion(
    PublicacionSeguimiento publicacion,
  ) async {
    _publicaciones.insert(0, publicacion);
    return publicacion;
  }
}
