import 'package:skala/domain/entities/sesion.dart';
import 'package:skala/domain/repositories/auth_repository.dart';

class RestaurarSesionUseCase {
  RestaurarSesionUseCase(this._repository);

  final AuthRepository _repository;

  Future<Sesion?> call() => _repository.restaurarSesion();
}
