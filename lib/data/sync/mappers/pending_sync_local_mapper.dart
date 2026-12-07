import 'dart:convert';

import 'package:skala/data/local/app_database_user_schema.dart';
import 'package:skala/domain/repositories/pending_sync_repository.dart';

// Fix: mapeo SQLite ↔ PendingSyncEntry; payload queda como JSON en TEXT.
abstract final class PendingSyncLocalMapper {
  static String get table => AppDatabaseUserSchema.tablePendingSync;

  static Map<String, Object?> toRow(PendingSyncEntry entry) => {
    'id': entry.id,
    'type': entry.type,
    'payload_json': jsonEncode(entry.payload),
    'created_at': entry.createdAtIso,
  };

  static PendingSyncEntry fromRow(Map<String, Object?> row) {
    final decoded = jsonDecode((row['payload_json'] as String?) ?? '{}');
    return PendingSyncEntry(
      id: (row['id'] as String?) ?? '',
      type: (row['type'] as String?) ?? '',
      payload: decoded is Map<String, dynamic> ? decoded : <String, dynamic>{},
      createdAtIso: (row['created_at'] as String?) ?? '',
    );
  }
}
