import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/data/auth/datasources/auth_remote_datasource.dart';
import 'package:skala/core/auth/auth_session_store.dart';
import 'package:skala/domain/entities/credenciales.dart';
import 'package:skala/domain/entities/sesion.dart';
import 'package:skala/domain/repositories/auth_repository.dart';
import 'package:skala/domain/repositories/sesion_local_repository.dart';

// Fix: login + persistencia + store; renovación silenciosa sin refresh API.
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._remote, this._sesionLocal, this._sessionStore);

  final AuthRemoteDatasource _remote;
  final SesionLocalRepository _sesionLocal;
  final AuthSessionStore _sessionStore;

  @override
  Future<Sesion> iniciarSesion(Credenciales credenciales) async {
    final sesion = await _remote.iniciarSesion(credenciales);
    await _sesionLocal.guardarSesion(sesion);
    await _sesionLocal.guardarCredenciales(credenciales);
    _sessionStore.setSesion(sesion);
    AppLogger.instance.info(
      'Sesión guardada; tokenLen=${sesion.token.length} expira=${sesion.expiraEn}',
      tag: 'Auth',
    );
    return sesion;
  }

  @override
  Future<Sesion?> restaurarSesion() async {
    final Sesion? local;
    try {
      local = await _sesionLocal.leerSesion();
    } on StorageException catch (e, st) {
      // Fix: si secure storage no responde (Keystore saturado), arrancar en
      // login en vez de dejar la app en la pantalla de carga. No borra nada.
      AppLogger.instance.error(
        'No se pudo leer la sesión guardada; se muestra login',
        error: e,
        stackTrace: st,
        tag: 'Auth',
      );
      _sessionStore.clear();
      return null;
    }
    if (local == null) {
      _sessionStore.clear();
      return null;
    }

    if (local.estaVigente) {
      _sessionStore.setSesion(local);
      AppLogger.instance.info('Sesión restaurada (token vigente)', tag: 'Auth');
      return local;
    }

    // Fix: API sin /refresh → re-login con credenciales guardadas.
    final Credenciales? credenciales;
    try {
      credenciales = await _sesionLocal.leerCredenciales();
    } on StorageException catch (e) {
      // Fix: sin poder leer credenciales se conserva la sesión local offline.
      AppLogger.instance.warning(
        'No se pudieron leer las credenciales: $e',
        tag: 'Auth',
      );
      _sessionStore.setSesion(local);
      return local;
    }
    if (credenciales == null) {
      // Fix: sesión nunca se borra salvo botón menú; token vencido sin creds → offline.
      AppLogger.instance.warning(
        'Token expirado sin credenciales; conservar sesión local offline',
        tag: 'Auth',
      );
      _sessionStore.setSesion(local);
      return local;
    }

    try {
      AppLogger.instance.info(
        'Token expirado; renovando sesión en silencio',
        tag: 'Auth',
      );
      return await iniciarSesion(credenciales);
    } catch (e, st) {
      // Fix: al reabrir, fallo de renovación no borra sesión; solo el botón menú cierra.
      AppLogger.instance.warning(
        'Renovación falló; conservar sesión local offline: $e',
        tag: 'Auth',
      );
      AppLogger.instance.error(
        'Renovación offline',
        error: e,
        stackTrace: st,
        tag: 'Auth',
      );
      _sessionStore.setSesion(local);
      return local;
    }
  }

  @override
  Future<Sesion?> reautenticar() async {
    final credenciales = await _sesionLocal.leerCredenciales();
    if (credenciales == null) return null;

    try {
      AppLogger.instance.info(
        'Backend rechazó el token vigente; reautenticando',
        tag: 'Auth',
      );
      return await iniciarSesion(credenciales);
    } catch (e, st) {
      AppLogger.instance.warning('Reautenticación falló: $e', tag: 'Auth');
      AppLogger.instance.error(
        'Reautenticación',
        error: e,
        stackTrace: st,
        tag: 'Auth',
      );
      return null;
    }
  }

  @override
  Future<void> cerrarSesion() async {
    // Fix: único camino que limpia sesión; lo dispara el botón del menú.
    _sessionStore.clear();
    await _sesionLocal.limpiarSesion();
  }
}
