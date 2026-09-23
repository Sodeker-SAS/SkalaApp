import 'package:skala/data/notificaciones/datasources/notificaciones_inbox_local_datasource.dart';
import 'package:skala/domain/entities/app_notificaciones.dart';
import 'package:skala/domain/repositories/notificaciones_inbox_repository.dart';

// Fix: cada operación aplica al usuario con sesión (identificacion); sin
// sesión la bandeja se ve vacía y no se guarda nada.
class NotificacionesInboxRepositoryImpl
    implements NotificacionesInboxRepository {
  NotificacionesInboxRepositoryImpl(
    this._localDatasource, {
    required String Function() currentUserId,
  }) : _currentUserId = currentUserId;

  final NotificacionesInboxLocalDatasource _localDatasource;
  final String Function() _currentUserId;

  String get _userId => _currentUserId().trim();

  @override
  Future<List<AppNotificaciones>> list() async {
    final userId = _userId;
    if (userId.isEmpty) return [];
    final all = await _localDatasource.readAll(userId);
    all.sort((a, b) => b.receivedAt.compareTo(a.receivedAt));
    return all;
  }

  @override
  Future<void> save(AppNotificaciones notification) async {
    final userId = _userId;
    if (userId.isEmpty) return;
    final all = await _localDatasource.readAll(userId);
    // Fix: mismo id (primer plano + toque) no se duplica.
    if (all.any((n) => n.id == notification.id)) return;
    all.add(notification);
    await _localDatasource.writeAll(userId, all);
  }

  @override
  Future<void> markRead(String id, DateTime when) async {
    final userId = _userId;
    if (userId.isEmpty) return;
    final all = await _localDatasource.readAll(userId);
    final index = all.indexWhere((n) => n.id == id);
    if (index == -1 || all[index].isRead) return;
    all[index] = all[index].markRead(when);
    await _localDatasource.writeAll(userId, all);
  }

  @override
  Future<int> deleteExpired(DateTime now, Duration retention) async {
    final userId = _userId;
    if (userId.isEmpty) return 0;
    final all = await _localDatasource.readAll(userId);
    final kept = all.where((n) => !n.isExpired(now, retention)).toList();
    final removed = all.length - kept.length;
    if (removed > 0) await _localDatasource.writeAll(userId, kept);
    return removed;
  }

  @override
  Future<void> clear() async {
    final userId = _userId;
    if (userId.isEmpty) return;
    await _localDatasource.clear(userId);
  }
}
