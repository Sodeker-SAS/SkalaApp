import 'package:skala/domain/repositories/push_notification_repository.dart';

class UnlinkPushUserUseCase {
  UnlinkPushUserUseCase(this._repository);

  final PushNotificationRepository _repository;

  Future<void> call() => _repository.unlinkUser();
}
