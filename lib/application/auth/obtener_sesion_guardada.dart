import 'package:skala/domain/entities/sesion.dart';
import 'package:skala/domain/repositories/sesion_local_repository.dart';

class ObtenerSesionGuardadaUseCase {
  ObtenerSesionGuardadaUseCase(this._repository);

  final SesionLocalRepository _repository;

  Future<Sesion?> call() => _repository.leerSesion();
}
