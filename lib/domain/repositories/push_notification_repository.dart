import 'package:skala/domain/entities/push_opened_event.dart';
import 'package:skala/domain/entities/push_user.dart';

abstract class PushNotificationRepository {
  Future<void> initialize(String appId);

  /// Fix: crea/identifica al usuario en el servicio push solo con sesión
  /// iniciada, para que el backend lo apunte con `external_id` o tags.
  /// También pide el permiso de notificaciones.
  Future<void> linkUser(PushUser user);

  Future<void> unlinkUser();

  Stream<PushOpenedEvent> get onNotificationOpened;
}
