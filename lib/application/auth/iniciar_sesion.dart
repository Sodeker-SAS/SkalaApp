import 'package:skala/core/error/app_exception.dart';
import 'package:skala/domian/entities/credenciales.dart';
import 'package:skala/domian/entities/sesion.dart';
import 'package:skala/domian/repositories/auth_repository.dart';

class IniciarSesionUseCase {
  IniciarSesionUseCase(this._repository);
  final AuthRepository _repository;

  // Fix: validación de negocio centralizada; la page no comprueba campos vacíos.
  Future<Sesion> call({
    required String usuario,
    required String contrasena,
  }) async {
    final usuarioLimpio = usuario.trim();
    final contrasenaLimpia = contrasena.trim();

    if (usuarioLimpio.isEmpty) {
      throw const ValidationException('Ingresa tu usuario');
    }
    if (contrasenaLimpia.isEmpty) {
      throw const ValidationException('Ingresa tu contraseña');
    }

    return _repository.iniciarSesion(
      Credenciales(usuario: usuarioLimpio, contrasena: contrasenaLimpia),
    );
  }
}
