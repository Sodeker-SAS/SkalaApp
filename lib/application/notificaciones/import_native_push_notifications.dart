import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domain/repositories/native_push_inbox_repository.dart';
import 'package:skala/domain/repositories/notificaciones_inbox_repository.dart';

/// Fix: pasa a la bandeja las push que llegaron con la app cerrada (guardadas
/// por el nativo). Sin sesión no se toca nada: quedan para el próximo ingreso.
class ImportNativePushNotificationsUseCase {
  ImportNativePushNotificationsUseCase(
    this._nativeRepository,
    this._inboxRepository, {
    required bool Function() hasSession,
    AppLogger? logger,
  }) : _hasSession = hasSession,
       _logger = logger ?? AppLogger.instance;

  static const _tag = 'Notificaciones';
  final NativePushInboxRepository _nativeRepository;
  final NotificacionesInboxRepository _inboxRepository;
  final bool Function() _hasSession;
  final AppLogger _logger;

  Future<void> call() async {
    if (!_hasSession()) return;
    try {
      final pending = await _nativeRepository.readPending();
      if (pending.isEmpty) return;
      // save() ignora ids ya guardados (primer plano o toque).
      for (final notification in pending) {
        await _inboxRepository.save(notification);
      }
      await _nativeRepository.removePending(pending.map((n) => n.id));
      _logger.info(
        '${pending.length} notificaciones nativas pasadas a la bandeja',
        tag: _tag,
      );
    } on AppException catch (e) {
      _logger.warning('No se pudo importar notificaciones nativas: $e', tag: _tag);
    }
  }
}
