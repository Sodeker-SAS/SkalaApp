import 'package:skala/domain/entities/app_notificaciones.dart';

abstract class NotificacionesInboxRepository {
  Future<List<AppNotificaciones>> list();

  Future<void> save(AppNotificaciones notification);

  Future<void> markRead(String id, DateTime when);

  Future<int> deleteExpired(DateTime now, Duration retention);

  Future<void> clear();
}
