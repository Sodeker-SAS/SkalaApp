import 'package:skala/data/notificaciones/datasources/native_push_inbox_local_datasource.dart';
import 'package:skala/domain/entities/app_notificaciones.dart';
import 'package:skala/domain/repositories/native_push_inbox_repository.dart';

class NativePushInboxRepositoryImpl implements NativePushInboxRepository {
  NativePushInboxRepositoryImpl(this._localDatasource);

  final NativePushInboxLocalDatasource _localDatasource;

  @override
  Future<List<AppNotificaciones>> readPending() => _localDatasource.readAll();

  @override
  Future<void> removePending(Iterable<String> ids) =>
      _localDatasource.removeAll(ids);
}
