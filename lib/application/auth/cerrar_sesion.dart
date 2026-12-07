import 'package:skala/core/error/app_exception.dart';
import 'package:skala/domain/repositories/auth_repository.dart';
import 'package:skala/domain/repositories/pending_sync_repository.dart';

class CerrarSesionUseCase {
  CerrarSesionUseCase(this._repository, this._pending);

  final AuthRepository _repository;
  final PendingSyncRepository _pending;

  // Fix: limpia store en memoria + prefs (perfil y credenciales).
  // Fix: con envíos offline en cola no se cierra sesión: se enviarían con el
  // token del siguiente usuario del dispositivo (o se perderían al limpiar).
  Future<void> call() async {
    final pendingCount = await _pending.count();
    if (pendingCount > 0) {
      throw ValidationException(
        pendingCount == 1
            ? 'Tienes 1 envío pendiente por sincronizar. Conéctate a internet '
                  'y espera a que se envíe antes de cerrar sesión.'
            : 'Tienes $pendingCount envíos pendientes por sincronizar. '
                  'Conéctate a internet y espera a que se envíen antes de '
                  'cerrar sesión.',
      );
    }
    await _repository.cerrarSesion();
  }
}
