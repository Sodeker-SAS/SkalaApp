import 'package:skala/application/notificaciones/import_native_push_notifications.dart';
import 'package:skala/application/notificaciones/notification_retention.dart';
import 'package:skala/domain/entities/app_notificaciones.dart';
import 'package:skala/domain/repositories/notificaciones_inbox_repository.dart';

class ListNotificationsUseCase {
  ListNotificationsUseCase(
    this._repository, {
    ImportNativePushNotificationsUseCase? importNative,
    DateTime Function()? now,
  }) : _importNative = importNative,
       _now = now ?? DateTime.now;

  final NotificacionesInboxRepository _repository;
  final ImportNativePushNotificationsUseCase? _importNative;
  final DateTime Function() _now;

  Future<List<AppNotificaciones>> call() async {
    // Fix: antes de listar, incluir las push que llegaron con la app cerrada.
    await _importNative?.call();
    await _repository.deleteExpired(_now(), notificationReadRetention);
    return _repository.list();
  }
}
