import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domian/repositories/pending_sync_repository.dart';

// Fix: cola de envíos offline en prefs; sin UI ni HTTP.
class PendingSyncLocalDatasource {
  PendingSyncLocalDatasource({AppLogger? logger})
      : _logger = logger ?? AppLogger.instance;

  static const _key = 'pending_sync_queue_v1';

  final AppLogger _logger;

  Future<List<PendingSyncEntry>> list() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw == null || raw.isEmpty) return const [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map((e) => PendingSyncEntry.fromJson(Map<String, dynamic>.from(e)))
          .where((e) => e.id.isNotEmpty && e.type.isNotEmpty)
          .toList();
    } catch (e, st) {
      _logger.error(
        'No se pudo leer cola pending',
        error: e,
        stackTrace: st,
        tag: 'PendingSync',
      );
      throw StorageException('No se pudo leer la cola offline', cause: e);
    }
  }

  Future<void> saveAll(List<PendingSyncEntry> entries) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(entries.map((e) => e.toJson()).toList());
      await prefs.setString(_key, encoded);
    } catch (e, st) {
      _logger.error(
        'No se pudo guardar cola pending',
        error: e,
        stackTrace: st,
        tag: 'PendingSync',
      );
      throw StorageException('No se pudo guardar la cola offline', cause: e);
    }
  }
}
