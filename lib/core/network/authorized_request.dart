import 'package:skala/core/auth/auth_session_store.dart';
import 'package:skala/core/auth/ensure_remote_session.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/core/network/api_client.dart';

/// Fix: todo proceso que llama al backend con token pasa por aquí; renueva
/// el token si venció y reintenta una vez ante 401. Antes dependía de cada
/// repo y varios (adjuntos de seguimiento, NC) iban con el token vencido.
class AuthorizedRequest {
  AuthorizedRequest(
    this._sessionStore,
    this._ensureSession, {
    AppLogger? logger,
  }) : _logger = logger ?? AppLogger.instance;

  final AuthSessionStore _sessionStore;
  final EnsureRemoteSession _ensureSession;
  final AppLogger _logger;

  static const _tag = 'Auth';

  Future<T> run<T>(Future<T> Function(String token) call) async {
    await _ensureSession.ensureVigenteIfNeeded();
    final token = ApiClient.requireToken(_sessionStore);
    try {
      return await call(token);
    } on AuthException {
      // Fix: si otra petición ya renovó mientras esta viajaba, se reintenta
      // con el token nuevo sin hacer otro login.
      if (_sessionStore.token == token) {
        final renewed = await _ensureSession.forzarRenovacion();
        if (!renewed) rethrow;
      }
      _logger.info('401 recibido; reintentando con token renovado', tag: _tag);
      return call(ApiClient.requireToken(_sessionStore));
    }
  }
}
