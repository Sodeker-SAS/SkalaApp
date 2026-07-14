import 'package:skala/domian/entities/seguimiento/publicacion_seguimiento.dart';

abstract class SeguimientoRepository {
  Future<List<PublicacionSeguimiento>> fetchPublicaciones();

  Future<List<PublicacionSeguimiento>> fetchPublicacionesPorRemision(
    String codigoRemision,
  );

  Future<PublicacionSeguimiento> guardarPublicacion(
    PublicacionSeguimiento publicacion,
  );
}
