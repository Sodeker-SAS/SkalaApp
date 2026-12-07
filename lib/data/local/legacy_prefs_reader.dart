import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:skala/core/logging/app_logger.dart';

// Fix: lectura tolerante de las claves viejas de prefs para la migración a
// SQLite; separado de LegacyPrefsMigrator para no pasar de 300 líneas.
// Anota cada clave leída para borrarla solo si la migración terminó bien.
class LegacyPrefsReader {
  LegacyPrefsReader(this._prefs, {AppLogger? logger})
    : _logger = logger ?? AppLogger.instance;

  static const _tag = 'LegacyPrefsMigrator';

  final SharedPreferences _prefs;
  final AppLogger _logger;
  final Set<String> migratedKeys = {};

  String? getString(String key) => _prefs.getString(key);

  double? getDouble(String key) => _prefs.getDouble(key);

  void markMigrated(String key) => migratedKeys.add(key);

  void markAllMigrated(Iterable<String> keys) => migratedKeys.addAll(keys);

  List<String> keysWithPrefix(String prefix) =>
      _prefs.getKeys().where((k) => k.startsWith(prefix)).toList();

  // Fix: registra la clave como migrada aunque venga vacía o corrupta, para
  // no reintentar una clave ilegible en cada arranque.
  List<Map<String, dynamic>> jsonList(String key) {
    if (!_prefs.containsKey(key)) return const [];
    migratedKeys.add(key);
    final decoded = decode(_prefs.getString(key));
    if (decoded is! List) return const [];
    return decoded.whereType<Map>().map(Map<String, dynamic>.from).toList();
  }

  Object? decode(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      return jsonDecode(raw);
    } on FormatException catch (e) {
      _logger.warning('Valor ilegible en prefs omitido: $e', tag: _tag);
      return null;
    }
  }
}
