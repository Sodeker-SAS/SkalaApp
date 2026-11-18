import 'package:skala/domain/entities/app_notificaciones.dart';
import 'package:skala/domain/entities/push_opened_event.dart';

abstract class PushNotificationRepository {
  Future<void> initialize(String appId);

  Future<void> linkUser(String externalId);

  Future<void> updateUserTags(Map<String, String> tags);

  Future<void> unlinkUser();

  Stream<PushOpenedEvent> get onNotificationOpened;

  Stream<AppNotificaciones> get onNotificationReceived;
}
