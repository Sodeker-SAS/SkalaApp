import 'package:skala/data/seguimiento/datasources/seguimiento_memory_datasource.dart';
import 'package:skala/domian/entities/seguimiento/publicacion_seguimiento.dart';
import 'package:skala/domian/repositories/seguimiento_repository.dart';

class SeguimientoRepositoryImpl implements SeguimientoRepository {
  SeguimientoRepositoryImpl(this._datasource);

  final SeguimientoMemoryDatasource _datasource;

  @override
  Future<List<PublicacionSeguimiento>> fetchPublicaciones() {
    return _datasource.fetchPublicaciones();
  }

  @override
  Future<List<PublicacionSeguimiento>> fetchPublicacionesPorRemision(
    String codigoRemision,
  ) {
    return _datasource.fetchPublicacionesPorRemision(codigoRemision);
  }

  @override
  Future<PublicacionSeguimiento> guardarPublicacion(
    PublicacionSeguimiento publicacion,
  ) {
    return _datasource.guardarPublicacion(publicacion);
  }
}
