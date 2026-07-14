import 'package:skala/domian/entities/seguimiento/publicacion_seguimiento.dart';
import 'package:skala/domian/repositories/seguimiento_repository.dart';

class GuardarPublicacionSeguimientoUseCase {
  GuardarPublicacionSeguimientoUseCase(this._repository);

  final SeguimientoRepository _repository;

  Future<PublicacionSeguimiento> call(PublicacionSeguimiento publicacion) {
    return _repository.guardarPublicacion(publicacion);
  }
}
