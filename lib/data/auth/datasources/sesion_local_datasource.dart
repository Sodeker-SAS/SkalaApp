import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/domain/entities/credenciales.dart';
import 'package:skala/domain/entities/sesion.dart';

class SesionLocalDatasource {
  SesionLocalDatasource({FlutterSecureStorage? secureStorage})
    : _secure =
          secureStorage ??
          const FlutterSecureStorage(
            aOptions: AndroidOptions(encryptedSharedPreferences: true),
          );

  final FlutterSecureStorage _secure;

  static const _keyUsuario = 'sesion_usuario';
  static const _keyToken = 'sesion_token';
  static const _keyNombre = 'sesion_nombre';
  static const _keyRol = 'sesion_rol';
  static const _keyIdentificacion = 'sesion_identificacion';
  static const _keyExpiraEn = 'sesion_expira_en';
  static const _keyVigenciaMinutos = 'sesion_vigencia_minutos';
  // Fix: claves de credenciales duplicadas provocaban "already defined"; una sola declaración.
  static const _keyCredEmail = 'sesion_cred_email';
  static const _keyCredPassword = 'sesion_cred_password';
  // Fix: tiempo máximo para leer de secure storage antes de rendirse.
  static const _readTimeout = Duration(seconds: 8);

  Future<void> guardar(Sesion sesion) async {
    try {
      await _secure.write(key: _keyUsuario, value: sesion.usuario);
      await _secure.write(key: _keyToken, value: sesion.token);
      await _secure.write(key: _keyNombre, value: sesion.nombre);
      await _secure.write(key: _keyRol, value: sesion.rol);
      await _secure.write(
        key: _keyIdentificacion,
        value: sesion.identificacion,
      );
      if (sesion.expiraEn != null) {
        await _secure.write(
          key: _keyExpiraEn,
          value: sesion.expiraEn!.toIso8601String(),
        );
      } else {
        await _secure.delete(key: _keyExpiraEn);
      }
      if (sesion.vigenciaMinutos != null) {
        await _secure.write(
          key: _keyVigenciaMinutos,
          value: sesion.vigenciaMinutos.toString(),
        );
      } else {
        await _secure.delete(key: _keyVigenciaMinutos);
      }
    } catch (e) {
      throw StorageException('No se pudo guardar la sesión', cause: e);
    }
  }

  Future<Sesion?> leer() async {
    try {
      // Fix: con el Keystore de Android saturado la lectura nunca respondía y
      // el arranque quedaba en la pantalla de carga; con límite falla y sigue.
      return await _leerSesion().timeout(_readTimeout);
    } catch (e) {
      throw StorageException('No se pudo leer la sesión guardada', cause: e);
    }
  }

  Future<Sesion?> _leerSesion() async {
    await _migrarDesdeSharedPreferencesSiHaceFalta();

    final usuario = await _secure.read(key: _keyUsuario);
    final token = await _secure.read(key: _keyToken);
    final nombre = await _secure.read(key: _keyNombre);
    final rol = await _secure.read(key: _keyRol);
    final identificacion = await _secure.read(key: _keyIdentificacion);
    if (usuario == null ||
        token == null ||
        nombre == null ||
        rol == null ||
        identificacion == null ||
        usuario.isEmpty ||
        token.isEmpty) {
      return null;
    }
    final expiraRaw = await _secure.read(key: _keyExpiraEn);
    final vigenciaRaw = await _secure.read(key: _keyVigenciaMinutos);
    return Sesion(
      usuario: usuario,
      token: token,
      nombre: nombre,
      rol: rol,
      identificacion: identificacion,
      expiraEn: expiraRaw != null ? DateTime.tryParse(expiraRaw) : null,
      vigenciaMinutos: vigenciaRaw != null ? int.tryParse(vigenciaRaw) : null,
    );
  }

  Future<void> guardarCredenciales(Credenciales credenciales) async {
    try {
      await _secure.write(key: _keyCredEmail, value: credenciales.usuario);
      await _secure.write(
        key: _keyCredPassword,
        value: credenciales.contrasena,
      );
    } catch (e) {
      throw StorageException(
        'No se pudieron guardar las credenciales de sesión',
        cause: e,
      );
    }
  }

  Future<Credenciales?> leerCredenciales() async {
    try {
      // Fix: mismo límite que leer(); también se llama en el arranque.
      return await _leerCredenciales().timeout(_readTimeout);
    } catch (e) {
      throw StorageException(
        'No se pudieron leer las credenciales de sesión',
        cause: e,
      );
    }
  }

  Future<Credenciales?> _leerCredenciales() async {
    await _migrarDesdeSharedPreferencesSiHaceFalta();

    final email = await _secure.read(key: _keyCredEmail);
    final password = await _secure.read(key: _keyCredPassword);
    if (email == null ||
        password == null ||
        email.isEmpty ||
        password.isEmpty) {
      return null;
    }
    return Credenciales(usuario: email, contrasena: password);
  }

  Future<void> limpiar() async {
    try {
      await _secure.delete(key: _keyUsuario);
      await _secure.delete(key: _keyToken);
      await _secure.delete(key: _keyNombre);
      await _secure.delete(key: _keyRol);
      await _secure.delete(key: _keyIdentificacion);
      await _secure.delete(key: _keyExpiraEn);
      await _secure.delete(key: _keyVigenciaMinutos);
      await _secure.delete(key: _keyCredEmail);
      await _secure.delete(key: _keyCredPassword);
    } catch (e) {
      throw StorageException('No se pudo cerrar la sesión', cause: e);
    }
  }

  bool _migrado = false;

  // Fix: usuarios que ya tenían sesión en SharedPreferences (texto plano) la
  // mueven una sola vez a secure storage, sin forzar un nuevo login.
  Future<void> _migrarDesdeSharedPreferencesSiHaceFalta() async {
    if (_migrado) return;
    _migrado = true;

    final yaExiste = await _secure.read(key: _keyToken);
    if (yaExiste != null) return;

    final prefs = await SharedPreferences.getInstance();
    final legacyToken = prefs.getString(_keyToken);
    if (legacyToken == null || legacyToken.isEmpty) return;

    final legacyUsuario = prefs.getString(_keyUsuario);
    final legacyNombre = prefs.getString(_keyNombre);
    final legacyRol = prefs.getString(_keyRol);
    final legacyIdentificacion = prefs.getString(_keyIdentificacion);
    final legacyExpiraEn = prefs.getString(_keyExpiraEn);
    final legacyVigencia = prefs.getInt(_keyVigenciaMinutos);
    final legacyEmail = prefs.getString(_keyCredEmail);
    final legacyPassword = prefs.getString(_keyCredPassword);

    if (legacyUsuario != null) {
      await _secure.write(key: _keyUsuario, value: legacyUsuario);
    }
    await _secure.write(key: _keyToken, value: legacyToken);
    if (legacyNombre != null) {
      await _secure.write(key: _keyNombre, value: legacyNombre);
    }
    if (legacyRol != null) await _secure.write(key: _keyRol, value: legacyRol);
    if (legacyIdentificacion != null) {
      await _secure.write(key: _keyIdentificacion, value: legacyIdentificacion);
    }
    if (legacyExpiraEn != null) {
      await _secure.write(key: _keyExpiraEn, value: legacyExpiraEn);
    }
    if (legacyVigencia != null) {
      await _secure.write(
        key: _keyVigenciaMinutos,
        value: legacyVigencia.toString(),
      );
    }
    if (legacyEmail != null) {
      await _secure.write(key: _keyCredEmail, value: legacyEmail);
    }
    if (legacyPassword != null) {
      // Fix: borra el rastro en texto plano una vez migrado a secure storage.
      await prefs.remove(_keyUsuario);
      await prefs.remove(_keyToken);
      await prefs.remove(_keyNombre);
      await prefs.remove(_keyRol);
      await prefs.remove(_keyIdentificacion);
      await prefs.remove(_keyExpiraEn);
      await prefs.remove(_keyVigenciaMinutos);
      await prefs.remove(_keyCredEmail);
      await prefs.remove(_keyCredPassword);
    }
  }
}
