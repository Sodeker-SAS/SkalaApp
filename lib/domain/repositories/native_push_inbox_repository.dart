import 'package:skala/domain/entities/app_notificaciones.dart';

/// Fix: push guardadas por el código nativo (app cerrada) pendientes de pasar
/// a la bandeja del usuario.
abstract class NativePushInboxRepository {
  Future<List<AppNotificaciones>> readPending();

  Future<void> removePending(Iterable<String> ids);
}
