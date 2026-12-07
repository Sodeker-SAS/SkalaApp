import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domain/entities/app_notificaciones.dart';
import 'package:skala/domain/repositories/notificaciones_inbox_repository.dart';

class SaveReceivedNotificationUseCase {
  SaveReceivedNotificationUseCase(this._repository, {AppLogger? logger})
    : _logger = logger ?? AppLogger.instance;

  static const _tag = 'Notificaciones';
  final NotificacionesInboxRepository _repository;
  final AppLogger _logger;

  Future<void> call(AppNotificaciones notification) async {
    if (notification.id.trim().isEmpty) {
      _logger.warning('Notificación sin id; no se guarda', tag: _tag);
      return;
    }
    try {
      await _repository.save(notification);
    } on AppException catch (e) {
      _logger.warning('No se pudo guardar la notificación: $e', tag: _tag);
    }
  }
}
