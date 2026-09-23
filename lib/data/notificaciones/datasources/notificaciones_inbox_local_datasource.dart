import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/domain/entities/app_notificaciones.dart';

// Fix: bandeja por usuario (una clave por identificacion). No la borra
// LocalUserDataCleaner: al volver a iniciar sesión el usuario recupera las suyas.
class NotificacionesInboxLocalDatasource {
  static const String _keyPrefix = 'notificaciones_inbox_';

  static String _key(String userId) => '$_keyPrefix$userId';

  Future<List<AppNotificaciones>> readAll(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key(userId));
      if (raw == null || raw.isEmpty) return [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(_fromJson)
          .whereType<AppNotificaciones>()
          .toList();
    } catch (e) {
      throw StorageException('No se pudo leer las notificaciones', cause: e);
    }
  }

  Future<void> writeAll(
    String userId,
    List<AppNotificaciones> notifications,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _key(userId),
        jsonEncode(notifications.map(_toJson).toList()),
      );
    } catch (e) {
      throw StorageException('No se pudo guardar las notificaciones', cause: e);
    }
  }

  Future<void> clear(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_key(userId));
    } catch (e) {
      throw StorageException('No se pudo limpiar las notificaciones', cause: e);
    }
  }

  static Map<String, dynamic> _toJson(AppNotificaciones n) => {
    'id': n.id,
    'title': n.title,
    'body': n.body,
    'receivedAt': n.receivedAt.toIso8601String(),
    'data': n.data,
    if (n.readAt != null) 'readAt': n.readAt!.toIso8601String(),
  };

  static AppNotificaciones? _fromJson(Map<String, dynamic> json) {
    final id = json['id'] as String? ?? '';
    final receivedAt = DateTime.tryParse(json['receivedAt'] as String? ?? '');
    if (id.isEmpty || receivedAt == null) return null;

    final rawData = json['data'];
    final readAtRaw = json['readAt'] as String?;
    return AppNotificaciones(
      id: id,
      title: json['title'] as String? ?? '',
      body: json['body'] as String? ?? '',
      receivedAt: receivedAt,
      data: rawData is Map
          ? rawData.map((k, v) => MapEntry(k.toString(), v.toString()))
          : const {},
      readAt: readAtRaw != null ? DateTime.tryParse(readAtRaw) : null,
    );
  }
}
