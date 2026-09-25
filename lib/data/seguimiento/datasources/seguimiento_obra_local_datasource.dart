import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/data/seguimiento/mappers/seguimiento_obra_mapper.dart';
import 'package:skala/domain/entities/seguimiento/seguimiento_obra.dart';

// Fix: cache por obra y por remisión del último listado remoto (sin internet).
class SeguimientoObraLocalDatasource {
  static const String _projectKeyPrefix = 'seguimientos_obra_';
  static const String _remisionKeyPrefix = 'seguimientos_remision_';

  Future<List<SeguimientoObra>> fetchByProject(String projectCode) =>
      _read('$_projectKeyPrefix$projectCode');

  Future<void> replaceByProject(
    String projectCode,
    List<SeguimientoObra> items,
  ) => _write('$_projectKeyPrefix$projectCode', items);

  Future<List<SeguimientoObra>> fetchByRemision(String remisionCode) =>
      _read('$_remisionKeyPrefix$remisionCode');

  Future<void> replaceByRemision(
    String remisionCode,
    List<SeguimientoObra> items,
  ) => _write('$_remisionKeyPrefix$remisionCode', items);

  Future<List<SeguimientoObra>> _read(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(key);
      if (raw == null || raw.isEmpty) return [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded
          .whereType<Map>()
          .map(
            (e) => SeguimientoObraMapper.fromJson(Map<String, dynamic>.from(e)),
          )
          .toList();
    } catch (e) {
      throw StorageException(
        'No se pudieron leer los seguimientos guardados',
        cause: e,
      );
    }
  }

  Future<void> _write(String key, List<SeguimientoObra> items) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(
        items.map(SeguimientoObraMapper.toJson).toList(),
      );
      await prefs.setString(key, encoded);
    } catch (e) {
      throw StorageException(
        'No se pudieron guardar los seguimientos',
        cause: e,
      );
    }
  }
}
