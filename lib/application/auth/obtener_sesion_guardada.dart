import 'package:skala/domian/entities/sesion.dart';
import 'package:skala/domian/repositories/sesion_local_repository.dart';

class ObtenerSesionGuardadaUseCase {
  ObtenerSesionGuardadaUseCase(this._repository);

  final SesionLocalRepository _repository;

  Future<Sesion?> call() => _repository.leerSesion();
}
