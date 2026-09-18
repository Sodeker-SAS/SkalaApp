import 'package:skala/domain/entities/push_user.dart';
import 'package:skala/domain/entities/sesion.dart';
import 'package:skala/domain/repositories/push_notification_repository.dart';

class LinkPushUserUseCase {
  LinkPushUserUseCase(this._repository);

  final PushNotificationRepository _repository;

  // Fix: mismos tags que la otra app para poder segmentar desde el backend.
  Future<void> call(Sesion session) => _repository.linkUser(
    PushUser(
      externalId: session.identificacion,
      tags: {
        'rol_name': session.rol,
        'identificacion': session.identificacion,
        'user_name': session.nombre,
      },
    ),
  );
}
