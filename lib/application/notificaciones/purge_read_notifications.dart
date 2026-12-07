import 'package:skala/application/notificaciones/notification_retention.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domain/repositories/notificaciones_inbox_repository.dart';

// Fix: se llama al arrancar la app; borra leídas con más de 7 días.
// Nunca lanza: una purga fallida se reintenta en el próximo arranque.
class PurgeReadNotificationsUseCase {
  PurgeReadNotificationsUseCase(
    this._repository, {
    DateTime Function()? now,
    AppLogger? logger,
  }) : _now = now ?? DateTime.now,
       _logger = logger ?? AppLogger.instance;

  static const _tag = 'Notificaciones';
  final NotificacionesInboxRepository _repository;
  final DateTime Function() _now;
  final AppLogger _logger;

  Future<void> call() async {
    try {
      final removed = await _repository.deleteExpired(
        _now(),
        notificationReadRetention,
      );
      if (removed > 0) {
        _logger.info('Notificaciones leídas purgadas: $removed', tag: _tag);
      }
    } on AppException catch (e) {
      _logger.warning('No se pudo purgar notificaciones: $e', tag: _tag);
    }
  }
}
