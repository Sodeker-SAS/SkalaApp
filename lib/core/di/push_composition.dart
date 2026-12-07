import 'package:skala/application/push/init_push.dart';
import 'package:skala/application/push/link_push_user.dart';
import 'package:skala/application/push/notify_driver_signed.dart';
import 'package:skala/application/push/unlink_push_user.dart';
import 'package:skala/core/config/app_env.dart';
import 'package:skala/core/di/core_singletons_composition.dart';
import 'package:skala/data/push/onesignal_push_repository_impl.dart';
import 'package:skala/data/push/onesignal_push_sender_remote_datasource.dart';
import 'package:skala/data/push/onesignal_push_sender_repository_impl.dart';
import 'package:skala/domain/entities/push_opened_event.dart';
import 'package:skala/domain/repositories/push_notification_repository.dart';

final PushNotificationRepository pushNotificationRepository =
    OneSignalPushRepositoryImpl();

// Fix: función (no singleton) para leer el App ID después de AppEnv.load().
InitPushUseCase createInitPushUseCase() =>
    InitPushUseCase(pushNotificationRepository, AppEnv.oneSignalAppId);

LinkPushUserUseCase createLinkPushUserUseCase() =>
    LinkPushUserUseCase(pushNotificationRepository);

UnlinkPushUserUseCase createUnlinkPushUserUseCase() =>
    UnlinkPushUserUseCase(pushNotificationRepository);

Stream<PushOpenedEvent> pushOpenedStream() =>
    pushNotificationRepository.onNotificationOpened;

//const _driverSignedRecipientRole = 'Instalador';
const _driverSignedRecipientExternalIds = ['123'];

NotifyDriverSignedUseCase createNotifyDriverSignedUseCase() =>
    NotifyDriverSignedUseCase(
      OnesignalPushSenderRepositoryImpl(
        OnesignalPushSenderRemoteDatasource(
          appId: AppEnv.oneSignalAppId,
          restApikey: AppEnv.oneSignalRestApiKey,
        ),
      ),
      recipientExternalIds: _driverSignedRecipientExternalIds,
      // Fix: nombre de obra y fecha desde la cache del conductor.
      remisiones: createRemisionRepository(),
    );
