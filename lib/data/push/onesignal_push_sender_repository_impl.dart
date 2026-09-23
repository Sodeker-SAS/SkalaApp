import 'package:skala/data/push/onesignal_push_sender_remote_datasource.dart';
import 'package:skala/domain/entities/outgoing_push.dart';
import 'package:skala/domain/repositories/push_sender_repository.dart';

class OnesignalPushSenderRepositoryImpl implements PushSenderRepository {
  OnesignalPushSenderRepositoryImpl(this._remoteDatasource);

  final OnesignalPushSenderRemoteDatasource _remoteDatasource;

  @override
  Future<void> sendToUsers(List<String> externalIds, OutgoingPush push) {
    return _remoteDatasource.send(
      target: {
        'include_aliases': {'external_id': externalIds},
      },
      title: push.title,
      message: push.message,
      data: push.data,
    );
  }

  @override
  Future<void> sendToTag(String key, String value, OutgoingPush push) {
    return _remoteDatasource.send(
      target: {
        'filters': [
          {'field': 'tag', 'key': key, 'relation': '=', 'value': value},
        ],
      },
      title: push.title,
      message: push.message,
      data: push.data,
    );
  }
}
