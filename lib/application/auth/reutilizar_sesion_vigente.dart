import 'package:skala/application/auth/obtener_sesion_guardada.dart';
import 'package:skala/core/auth/auth_session_store.dart';
import 'package:skala/domain/entities/sesion.dart';

class ReutilizarSesionVigenteUseCase {
  ReutilizarSesionVigenteUseCase(this._getSavedSession, this._sessionStore);

  final ObtenerSesionGuardadaUseCase _getSavedSession;
  final AuthSessionStore _sessionStore;

  Future<Sesion?> call() async {
    final saved = await _getSavedSession();
    if (saved == null || !saved.estaVigente) return null;
    _sessionStore.setSesion(saved);
    return saved;
  }
}
