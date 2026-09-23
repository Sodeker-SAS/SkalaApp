import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:skala/application/notificaciones/list_notification.dart';
import 'package:skala/application/notificaciones/mark_notification_read.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/error/error_mapper.dart';
import 'package:skala/domain/entities/app_notificaciones.dart';

// Fix: estado de la bandeja para la lista y el contador de la campana.
class NotificacionesController extends ChangeNotifier {
  NotificacionesController(
    this._list,
    this._markRead, {
    required Stream<void> inboxChanges,
  }) {
    _changesSub = inboxChanges.listen((_) => load());
  }

  final ListNotificationsUseCase _list;
  final MarkNotificationReadUseCase _markRead;
  late final StreamSubscription<void> _changesSub;

  List<AppNotificaciones> _items = const [];
  bool _isLoading = false;
  String? _errorMessage;

  List<AppNotificaciones> get items => _items;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get unreadCount => _items.where((n) => !n.isRead).length;

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();
    try {
      _items = await _list();
      _errorMessage = null;
    } on AppException catch (e) {
      _errorMessage = ErrorMapper.toUserMessage(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> markRead(AppNotificaciones notification) async {
    if (notification.isRead) return;
    try {
      await _markRead(notification.id);
    } on AppException catch (e) {
      _errorMessage = ErrorMapper.toUserMessage(e);
    }
    await load();
  }

  @override
  void dispose() {
    _changesSub.cancel();
    super.dispose();
  }
}
