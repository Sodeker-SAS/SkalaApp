import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/domain/entities/app_notificaciones.dart';

// Fix: lee las push que PushInboxServiceExtension.kt guardó en
// FlutterSharedPreferences (una clave por notificación) con la app cerrada.
class NativePushInboxLocalDatasource {
  // Debe coincidir con KEY_PREFIX de PushInboxServiceExtension.kt (sin "flutter.").
  static const String keyPrefix = 'push_inbox_native_';

  Future<List<AppNotificaciones>> readAll() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      // Fix: el nativo escribe por fuera del cache de Dart; sin reload no se ven.
      await prefs.reload();
      final result = <AppNotificaciones>[];
      for (final key in prefs.getKeys()) {
        if (!key.startsWith(keyPrefix)) continue;
        final raw = prefs.getString(key);
        if (raw == null || raw.isEmpty) continue;
        final notification = _tryParse(raw);
        if (notification != null) result.add(notification);
      }
      return result;
    } catch (e) {
      throw StorageException(
        'No se pudo leer las notificaciones nativas',
        cause: e,
      );
    }
  }

  Future<void> removeAll(Iterable<String> ids) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      for (final id in ids) {
        await prefs.remove('$keyPrefix$id');
      }
    } catch (e) {
      throw StorageException(
        'No se pudo limpiar las notificaciones nativas',
        cause: e,
      );
    }
  }

  // Fix: una entrada corrupta no debe bloquear la importación de las demás.
  static AppNotificaciones? _tryParse(String raw) {
    try {
      return _fromJson(jsonDecode(raw));
    } on FormatException {
      return null;
    }
  }

  static AppNotificaciones? _fromJson(Object? decoded) {
    if (decoded is! Map) return null;
    final id = decoded['id']?.toString() ?? '';
    final millis = decoded['receivedAtMillis'];
    if (id.isEmpty || millis is! num) return null;

    final rawData = decoded['data'];
    return AppNotificaciones(
      id: id,
      title: decoded['title']?.toString() ?? '',
      body: decoded['body']?.toString() ?? '',
      receivedAt: DateTime.fromMillisecondsSinceEpoch(millis.toInt()),
      data: rawData is Map
          ? rawData.map((k, v) => MapEntry(k.toString(), v.toString()))
          : const {},
    );
  }
}
