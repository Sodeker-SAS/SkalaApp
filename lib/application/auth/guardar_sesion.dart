import 'package:skala/domian/entities/sesion.dart';
import 'package:skala/domian/repositories/sesion_local_repository.dart';

class GuardarSesionUseCase {
  GuardarSesionUseCase(this._repository);

  final SesionLocalRepository _repository;

  Future<void> call(Sesion sesion) => _repository.guardarSesion(sesion);
}
