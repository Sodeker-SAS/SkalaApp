import 'package:shared_preferences/shared_preferences.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/domian/entities/sesion.dart';

class SesionLocalDatasource {
  static const _keyUsuario = 'sesion_usuario';
  static const _keyToken = 'sesion_token';

  Future<void> guardar(Sesion sesion) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyUsuario, sesion.usuario);
      await prefs.setString(_keyToken, sesion.token);
    } catch (e) {
      throw StorageException(
        'No se pudo guardar la sesión',
        cause: e,
      );
    }
  }

  Future<Sesion?> leer() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final usuario = prefs.getString(_keyUsuario);
      final token = prefs.getString(_keyToken);
      if (usuario == null ||
          token == null ||
          usuario.isEmpty ||
          token.isEmpty) {
        return null;
      }
      return Sesion(usuario: usuario, token: token);
    } catch (e) {
      throw StorageException(
        'No se pudo leer la sesión guardada',
        cause: e,
      );
    }
  }

  Future<void> limpiar() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_keyUsuario);
      await prefs.remove(_keyToken);
    } catch (e) {
      throw StorageException(
        'No se pudo cerrar la sesión',
        cause: e,
      );
    }
  }
}
