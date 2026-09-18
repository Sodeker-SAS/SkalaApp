import 'dart:async';

import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domain/entities/push_opened_event.dart';
import 'package:skala/domain/entities/push_user.dart';
import 'package:skala/domain/repositories/push_notification_repository.dart';

class OneSignalPushRepositoryImpl implements PushNotificationRepository {
  static const _tag = 'OneSignalPush';

  // Fix: stream de una sola suscripción; bufferiza el toque que abre la app
  // en frío hasta que el router empiece a escuchar.
  final _openedController = StreamController<PushOpenedEvent>();
  bool _initialized = false;

  @override
  Stream<PushOpenedEvent> get onNotificationOpened => _openedController.stream;

  @override
  Future<void> initialize(String appId) async {
    if (_initialized) return;
    try {
      await OneSignal.consentRequired(true);
      OneSignal.initialize(appId);
      OneSignal.Notifications.addClickListener(_onClick);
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
  Future<void> linkUser(PushUser user) async {
    if (!_initialized || user.externalId.isEmpty) return;
    try {
      await OneSignal.consentGiven(true);
      await OneSignal.login(user.externalId);
      await OneSignal.User.addTags(user.tags);
      await OneSignal.User.pushSubscription.optIn();
      await OneSignal.consentGiven(true);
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
    _openedController.add(PushOpenedEvent(data: data));
  }
}
