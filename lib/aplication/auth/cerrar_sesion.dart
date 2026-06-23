import 'package:skala/domian/repositories/sesion_local_repository.dart';

class CerrarSesionUseCase {
  CerrarSesionUseCase(this._repository);

  final SesionLocalRepository _repository;

  Future<void> call() => _repository.limpiarSesion();
}
