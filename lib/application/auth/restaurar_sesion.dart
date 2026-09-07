import 'package:skala/domian/entities/sesion.dart';
import 'package:skala/domian/repositories/auth_repository.dart';

class RestaurarSesionUseCase {
  RestaurarSesionUseCase(this._repository);

  final AuthRepository _repository;

  Future<Sesion?> call() => _repository.restaurarSesion();
}
