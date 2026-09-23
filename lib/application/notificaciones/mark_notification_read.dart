import 'package:skala/domain/repositories/notificaciones_inbox_repository.dart';

// Fix: se marca leída al tocarla en la lista o en la barra del sistema;
// desde ese momento corren los 7 días.
class MarkNotificationReadUseCase {
  MarkNotificationReadUseCase(this._repository, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final NotificacionesInboxRepository _repository;
  final DateTime Function() _now;

  Future<void> call(String id) async {
    final notificationId = id.trim();
    if (notificationId.isEmpty) return;
    await _repository.markRead(notificationId, _now());
  }
}
