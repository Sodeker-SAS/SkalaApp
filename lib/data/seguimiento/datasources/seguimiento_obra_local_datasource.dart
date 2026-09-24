import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/data/seguimiento/mappers/seguimiento_obra_mapper.dart';
import 'package:skala/domain/entities/seguimiento/seguimiento_obra.dart';

// Fix: cache por obra del último listado remoto, para verlo sin internet.
class SeguimientoObraLocalDatasource {
  static const String _keyPrefix = 'seguimientos_obra_';

  Future<List<SeguimientoObra>> fetchByProject(String projectCode) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('$_keyPrefix$projectCode');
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

  Future<void> replaceByProject(
    String projectCode,
    List<SeguimientoObra> items,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(
        items.map(SeguimientoObraMapper.toJson).toList(),
      );
      await prefs.setString('$_keyPrefix$projectCode', encoded);
    } catch (e) {
      throw StorageException(
        'No se pudieron guardar los seguimientos de la obra',
        cause: e,
      );
    }
  }
}
