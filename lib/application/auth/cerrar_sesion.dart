import 'package:skala/domian/repositories/auth_repository.dart';

class CerrarSesionUseCase {
  CerrarSesionUseCase(this._repository);

  final AuthRepository _repository;

  // Fix: limpia store en memoria + prefs (perfil y credenciales).
  Future<void> call() => _repository.cerrarSesion();
}
