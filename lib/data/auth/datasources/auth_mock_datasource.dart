import 'package:skala/core/error/app_exception.dart';
import 'package:skala/domian/entities/credenciales.dart';
import 'package:skala/domian/entities/sesion.dart';

class AuthMockDatasource {
  // Fix: mock hasta tener API; credenciales de prueba documentadas.
  static const _usuarioValido = 'admin';
  static const _contrasenaValida = '1234';

  Future<Sesion> iniciarSesion(Credenciales credenciales) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));

    if (credenciales.usuario == _usuarioValido &&
        credenciales.contrasena == _contrasenaValida) {
      return Sesion(usuario: credenciales.usuario, token: 'mock-token');
    }

    throw const AuthException('Usuario o contraseña incorrecta');
  }
}
