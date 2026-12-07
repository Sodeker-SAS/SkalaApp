import 'package:skala/core/auth/auth_session_store.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domain/repositories/auth_repository.dart';

/// Fix: con red, renueva token vencido antes del GET; no confunde sesión con offline.
class EnsureRemoteSession {
  EnsureRemoteSession(this._auth, this._sessionStore, {AppLogger? logger})
    : _logger = logger ?? AppLogger.instance;

  final AuthRepository _auth;
  final AuthSessionStore _sessionStore;
  final AppLogger _logger;

  // Fix: renovación en curso compartida; antes cada petición concurrente con
  // token vencido hacía su propio login (3 "Sesión guardada" seguidos) y el
  // backend podía invalidar el token que usaban las demás.
  Future<bool>? _renewal;

  /// Si el token ya no está vigente, intenta [AuthRepository.restaurarSesion].
  Future<bool> ensureVigenteIfNeeded() async {
    if (_sessionStore.sesionVigente) return true;

    return _singleFlight(() async {
      _logger.info(
        'Token no vigente; renovando sesión antes de API',
        tag: 'Auth',
      );
      await _auth.restaurarSesion();
      final ok = _sessionStore.sesionVigente;
      if (!ok) {
        _logger.warning(
          'No se pudo obtener token vigente; se usará cache local',
          tag: 'Auth',
        );
      }
      return ok;
    });
  }

  /// Fix: fuerza reautenticación aunque el token parezca vigente localmente —
  /// cubre el 401 real de un backend que invalidó la sesión (p.ej. se limpió
  /// la DB) sin que el token local haya expirado todavía.
  Future<bool> forzarRenovacion() {
    return _singleFlight(() async {
      _logger.info(
        '401 con token "vigente"; forzando reautenticación',
        tag: 'Auth',
      );
      await _auth.reautenticar();
      return _sessionStore.sesionVigente;
    });
  }

  Future<bool> _singleFlight(Future<bool> Function() renew) {
    final current = _renewal;
    if (current != null) return current;
    final renewal = renew().whenComplete(() => _renewal = null);
    _renewal = renewal;
    return renewal;
  }
}
