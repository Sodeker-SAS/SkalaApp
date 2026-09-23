import 'dart:async';

import 'package:skala/application/notificaciones/mark_notification_read.dart';
import 'package:skala/application/notificaciones/save_received_notification.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domain/entities/app_notificaciones.dart';
import 'package:skala/domain/repositories/push_notification_repository.dart';

class NotificationInboxListener {
  NotificationInboxListener(
    this._pushRepository,
    this._save,
    this._markRead, {
    AppLogger? logger,
  }) : _logger = logger ?? AppLogger.instance;

  static const _tag = 'Notificaciones';
  final PushNotificationRepository _pushRepository;
  final SaveReceivedNotificationUseCase _save;
  final MarkNotificationReadUseCase _markRead;
  final AppLogger _logger;

  final _changesController = StreamController<void>.broadcast();
  StreamSubscription<void>? _subscription;

  Stream<void> get onInboxChanged => _changesController.stream;

  void start() {
    _subscription ??= _pushRepository.onNotificationReceived
        .asyncMap(_handle)
        .listen((_) {});
  }

  Future<void> _handle(AppNotificaciones notification) async {
    await _save(notification);
    if (notification.isRead) {
      try {
        await _markRead(notification.id);
      } on AppException catch (e) {
        _logger.warning('No se pudo marcar leída: $e', tag: _tag);
      }
    }
    _changesController.add(null);
  }

  Future<void> dispose() async {
    await _subscription?.cancel();
    _subscription = null;
    await _changesController.close();
  }
}
