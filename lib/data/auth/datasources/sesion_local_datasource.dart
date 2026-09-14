import 'package:shared_preferences/shared_preferences.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/domain/entities/credenciales.dart';
import 'package:skala/domain/entities/sesion.dart';

class SesionLocalDatasource {
  static const _keyUsuario = 'sesion_usuario';
  static const _keyToken = 'sesion_token';
  static const _keyNombre = 'sesion_nombre';
  static const _keyRol = 'sesion_rol';
  static const _keyIdentificacion = 'sesion_identificacion';
  static const _keyExpiraEn = 'sesion_expira_en';
  static const _keyVigenciaMinutos = 'sesion_vigencia_minutos';
  // Fix: credenciales para renovar token al expirar (API sin refresh).
  static const _keyCredEmail = 'sesion_cred_email';
  static const _keyCredPassword = 'sesion_cred_password';

  Future<void> guardar(Sesion sesion) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyUsuario, sesion.usuario);
      await prefs.setString(_keyToken, sesion.token);
      await prefs.setString(_keyNombre, sesion.nombre);
      await prefs.setString(_keyRol, sesion.rol);
      await prefs.setString(_keyIdentificacion, sesion.identificacion);
      if (sesion.expiraEn != null) {
        await prefs.setString(_keyExpiraEn, sesion.expiraEn!.toIso8601String());
      }
      if (sesion.vigenciaMinutos != null) {
        await prefs.setInt(_keyVigenciaMinutos, sesion.vigenciaMinutos!);
      }
    } catch (e) {
      throw StorageException('No se pudo guardar la sesión', cause: e);
    }
  }

  Future<Sesion?> leer() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final usuario = prefs.getString(_keyUsuario);
      final token = prefs.getString(_keyToken);
      final nombre = prefs.getString(_keyNombre);
      final rol = prefs.getString(_keyRol);
      final identificacion = prefs.getString(_keyIdentificacion);
      if (usuario == null ||
          token == null ||
          nombre == null ||
          rol == null ||
          identificacion == null ||
          usuario.isEmpty ||
          token.isEmpty) {
        return null;
      }
      final expiraRaw = prefs.getString(_keyExpiraEn);
      return Sesion(
        usuario: usuario,
        token: token,
        nombre: nombre,
        rol: rol,
        identificacion: identificacion,
        expiraEn: expiraRaw != null ? DateTime.tryParse(expiraRaw) : null,
        vigenciaMinutos: prefs.getInt(_keyVigenciaMinutos),
      );
    } catch (e) {
      throw StorageException('No se pudo leer la sesión guardada', cause: e);
    }
  }

  Future<void> guardarCredenciales(Credenciales credenciales) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyCredEmail, credenciales.usuario);
      await prefs.setString(_keyCredPassword, credenciales.contrasena);
    } catch (e) {
      throw StorageException(
        'No se pudieron guardar las credenciales de sesión',
        cause: e,
      );
    }
  }

  Future<Credenciales?> leerCredenciales() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final email = prefs.getString(_keyCredEmail);
      final password = prefs.getString(_keyCredPassword);
      if (email == null ||
          password == null ||
          email.isEmpty ||
          password.isEmpty) {
        return null;
      }
      return Credenciales(usuario: email, contrasena: password);
    } catch (e) {
      throw StorageException(
        'No se pudieron leer las credenciales de sesión',
        cause: e,
      );
    }
  }

  Future<void> limpiar() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_keyUsuario);
      await prefs.remove(_keyToken);
      await prefs.remove(_keyNombre);
      await prefs.remove(_keyRol);
      await prefs.remove(_keyIdentificacion);
      await prefs.remove(_keyExpiraEn);
      await prefs.remove(_keyVigenciaMinutos);
      await prefs.remove(_keyCredEmail);
      await prefs.remove(_keyCredPassword);
    } catch (e) {
      throw StorageException('No se pudo cerrar la sesión', cause: e);
    }
  }
}
