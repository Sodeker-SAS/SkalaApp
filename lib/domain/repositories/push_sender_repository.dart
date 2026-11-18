import 'package:skala/domain/entities/outgoing_push.dart';

abstract class PushSenderRepository {
  Future<void> sendToUsers(List<String> externalIds, OutgoingPush push);

  Future<void> sendToTag(String key, String value, OutgoingPush push);
}
