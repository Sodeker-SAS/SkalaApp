import 'package:skala/application/notificaciones/import_native_push_notifications.dart';
import 'package:skala/application/notificaciones/list_notification.dart';
import 'package:skala/application/notificaciones/mark_notification_read.dart';
import 'package:skala/application/notificaciones/notification_inbox_listener.dart';
import 'package:skala/application/notificaciones/purge_read_notifications.dart';
import 'package:skala/application/notificaciones/save_received_notification.dart';
import 'package:skala/core/di/core_singletons_composition.dart';
import 'package:skala/core/di/push_composition.dart';
import 'package:skala/data/notificaciones/datasources/native_push_inbox_local_datasource.dart';
import 'package:skala/data/notificaciones/datasources/notificaciones_inbox_local_datasource.dart';
import 'package:skala/data/notificaciones/native_push_inbox_repository_impl.dart';
import 'package:skala/data/notificaciones/notificaciones_inbox_repository_impl.dart';
import 'package:skala/domain/repositories/notificaciones_inbox_repository.dart';
import 'package:skala/presentation/controller/notificaciones_controller.dart';

// Fix: bandeja filtrada por la identificacion de la sesión actual.
final NotificacionesInboxRepository notificacionesInboxRepository =
    NotificacionesInboxRepositoryImpl(
      NotificacionesInboxLocalDatasource(),
      currentUserId: () => authSessionStore.sesion?.identificacion ?? '',
    );

final NotificationInboxListener _notificationInboxListener =
    NotificationInboxListener(
      pushNotificationRepository,
      SaveReceivedNotificationUseCase(notificacionesInboxRepository),
      MarkNotificationReadUseCase(notificacionesInboxRepository),
    );

// Fix: push guardadas por el nativo (Android) con la app cerrada.
final ImportNativePushNotificationsUseCase _importNativePush =
    ImportNativePushNotificationsUseCase(
      NativePushInboxRepositoryImpl(NativePushInboxLocalDatasource()),
      notificacionesInboxRepository,
      hasSession: () => authSessionStore.hasSesion,
    );

// Fix: singleton compartido por la campana (contador) y la lista.
final NotificacionesController notificacionesController =
    NotificacionesController(
      ListNotificationsUseCase(
        notificacionesInboxRepository,
        importNative: _importNativePush,
      ),
      MarkNotificationReadUseCase(notificacionesInboxRepository),
      inboxChanges: _notificationInboxListener.onInboxChanged,
    );

// Fix: llamar después de restaurar la sesión (ver app_go._bootstrapSesion).
Future<void> startNotificationInbox() async {
  _notificationInboxListener.start();
  await _importNativePush();
  await PurgeReadNotificationsUseCase(notificacionesInboxRepository)();
}
