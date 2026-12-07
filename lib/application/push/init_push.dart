import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domain/repositories/push_notification_repository.dart';

class InitPushUseCase {
  InitPushUseCase(this._repository, this._appId);

  final PushNotificationRepository _repository;
  final String _appId;

  Future<void> call() async {
    // Fix: sin App ID el push queda deshabilitado, no rompe el arranque.
    if (_appId.isEmpty) {
      AppLogger.instance.warning(
        'ONESIGNAL_APP_ID vacío; push deshabilitado',
        tag: 'Push',
      );
      return;
    }
    await _repository.initialize(_appId);
  }
}
