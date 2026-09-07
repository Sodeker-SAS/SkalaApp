import 'package:skala/domian/entities/seguimiento/publicacion_seguimiento.dart';
import 'package:skala/domian/repositories/seguimiento_repository.dart';

class CargarPublicacionesSeguimientoUseCase {
  CargarPublicacionesSeguimientoUseCase(this._repository);

  final SeguimientoRepository _repository;

  Future<List<PublicacionSeguimiento>> call({String? codigoRemision}) {
    if (codigoRemision == null || codigoRemision.isEmpty) {
      return _repository.fetchPublicaciones();
    }
    return _repository.fetchPublicacionesPorRemision(codigoRemision);
  }
}
