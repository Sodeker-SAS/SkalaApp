import 'package:skala/application/notificaciones/notification_retention.dart';
import 'package:skala/domain/entities/app_notificaciones.dart';
import 'package:skala/domain/repositories/notificaciones_inbox_repository.dart';

class ListNotificationsUseCase {
  ListNotificationsUseCase(this._repository, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final NotificacionesInboxRepository _repository;
  final DateTime Function() _now;

  Future<List<AppNotificaciones>> call() async {
    await _repository.deleteExpired(_now(), notificationReadRetention);
    return _repository.list();
  }
}
