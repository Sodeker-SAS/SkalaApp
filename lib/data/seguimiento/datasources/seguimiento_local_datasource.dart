import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/domian/entities/seguimiento/publicacion_seguimiento.dart';

// Fix: persistencia local de publicaciones de seguimiento (antes solo en
// memoria vía SeguimientoMemoryDatasource; se perdían al reiniciar la app).
class SeguimientoLocalDatasource {
  static const String _key = 'seguimiento_publicaciones';

  Future<List<PublicacionSeguimiento>> fetchPublicaciones() async {
    return _leerTodas();
  }

  Future<List<PublicacionSeguimiento>> fetchPublicacionesPorRemision(
    String codigoRemision,
  ) async {
    final todas = await _leerTodas();
    return todas.where((p) => p.perteneceARemision(codigoRemision)).toList();
  }

  Future<PublicacionSeguimiento> guardarPublicacion(
    PublicacionSeguimiento publicacion,
  ) async {
    try {
      final actuales = await _leerTodas();
      // Fix: más reciente primero — mismo orden que tenía el datasource en memoria.
      actuales.insert(0, publicacion);

      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(actuales.map(_toJson).toList());
      await prefs.setString(_key, encoded);
      return publicacion;
    } catch (e) {
      throw StorageException(
        'No se pudo guardar la publicación de seguimiento',
        cause: e,
      );
    }
  }

  Future<List<PublicacionSeguimiento>> _leerTodas() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw == null || raw.isEmpty) return [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded
          .whereType<Map>()
          .map((e) => _fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (e) {
      throw StorageException(
        'No se pudieron leer las publicaciones de seguimiento',
        cause: e,
      );
    }
  }

  Map<String, dynamic> _toJson(PublicacionSeguimiento p) => {
        'id': p.id,
        'texto': p.texto,
        'codigosRemision': p.codigosRemision,
        'fecha': p.fecha.toIso8601String(),
        'rutasImagen': p.rutasImagen,
      };

  PublicacionSeguimiento _fromJson(Map<String, dynamic> json) {
    return PublicacionSeguimiento(
      id: (json['id'] as String?) ?? '',
      texto: (json['texto'] as String?) ?? '',
      codigosRemision:
          (json['codigosRemision'] as List?)?.whereType<String>().toList() ??
              const [],
      fecha: DateTime.tryParse((json['fecha'] as String?) ?? '') ??
          DateTime.now(),
      rutasImagen:
          (json['rutasImagen'] as List?)?.whereType<String>().toList() ??
              const [],
    );
  }
}
