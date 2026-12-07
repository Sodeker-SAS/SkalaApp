import 'dart:async';

import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domain/entities/app_notificaciones.dart';
import 'package:skala/domain/entities/push_opened_event.dart';
import 'package:skala/domain/repositories/push_notification_repository.dart';

class OneSignalPushRepositoryImpl implements PushNotificationRepository {
  static const _tag = 'OneSignalPush';
  static const _linkTimeout = Duration(seconds: 10);

  final _openedController = StreamController<PushOpenedEvent>();
  bool _initialized = false;

  final _receivedController = StreamController<AppNotificaciones>();

  @override
  Stream<AppNotificaciones> get onNotificationReceived =>
      _receivedController.stream;

  @override
  Stream<PushOpenedEvent> get onNotificationOpened => _openedController.stream;

  @override
  Future<void> initialize(String appId) async {
    if (_initialized) return;
    try {
      await OneSignal.consentRequired(true);
      OneSignal.initialize(appId);
      OneSignal.Notifications.addClickListener(_onClick);
      OneSignal.Notifications.addForegroundWillDisplayListener(_onForeground);
      _initialized = true;
    } catch (error, stackTrace) {
      AppLogger.instance.error(
        'No se pudo inicializar OneSignal',
        error: error,
        stackTrace: stackTrace,
        tag: _tag,
      );
    }
  }

  @override
  Future<void> linkUser(String externalId) async {
    if (!_initialized || externalId.isEmpty) return;
    try {
      // Fix: el SDK a veces no completa el Future; con timeout queda en el
      // log en vez de colgarse en silencio.
      await OneSignal.consentGiven(true).timeout(_linkTimeout);
      await OneSignal.login(externalId).timeout(_linkTimeout);
      await OneSignal.User.pushSubscription.optIn().timeout(_linkTimeout);
    } catch (error, stackTrace) {
      AppLogger.instance.error(
        'No se pudo asociar el usuario a OneSignal',
        error: error,
        stackTrace: stackTrace,
        tag: _tag,
      );
    }
  }

  @override
  Future<void> updateUserTags(Map<String, String> tags) async {
    if (!_initialized) return;
    try {
      await OneSignal.User.addTags(tags);
    } catch (error, stackTrace) {
      AppLogger.instance.error(
        'No se pudieron actualizar los tags de OneSignal',
        error: error,
        stackTrace: stackTrace,
        tag: _tag,
      );
    }
  }

  @override
  Future<void> unlinkUser() async {
    if (!_initialized) return;
    try {
      await OneSignal.logout();
    } catch (error, stackTrace) {
      AppLogger.instance.error(
        'No se pudo desasociar el usuario de OneSignal',
        error: error,
        stackTrace: stackTrace,
        tag: _tag,
      );
    }
  }

  void _onClick(OSNotificationClickEvent event) {
    final data = event.notification.additionalData ?? const <String, dynamic>{};
    // Fix: tocarla = leerla; la bandeja arranca los 7 días desde aquí.
    _receivedController.add(
      _toInbox(event.notification, readAt: DateTime.now()),
    );
    _openedController.add(PushOpenedEvent(data: data));
  }

  // Fix: sin preventDefault la push se sigue mostrando en la barra.
  void _onForeground(OSNotificationWillDisplayEvent event) {
    _receivedController.add(_toInbox(event.notification));
  }

  static AppNotificaciones _toInbox(OSNotification n, {DateTime? readAt}) {
    final raw = n.additionalData ?? const <String, dynamic>{};
    return AppNotificaciones(
      id: n.notificationId,
      title: n.title ?? '',
      body: n.body ?? '',
      receivedAt: DateTime.now(),
      data: raw.map((k, v) => MapEntry(k, v?.toString() ?? '')),
      readAt: readAt,
    );
  }
}
