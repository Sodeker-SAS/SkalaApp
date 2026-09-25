import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/domain/entities/seguimiento/publicacion_seguimiento.dart';
import 'package:skala/domain/entities/seguimiento/seguimiento_image_source.dart';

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

  Future<void> marcarSincronizado(String id) async {
    try {
      final actuales = await _leerTodas();
      final index = actuales.indexWhere((p) => p.id == id);
      if (index == -1) return;

      final actual = actuales[index];
      actuales[index] = PublicacionSeguimiento(
        id: actual.id,
        texto: actual.texto,
        codigosRemision: actual.codigosRemision,
        fecha: actual.fecha,
        rutasImagen: actual.rutasImagen,
        syncedAt: DateTime.now(),
        projectCode: actual.projectCode,
        remisionCode: actual.remisionCode,
        imageSources: actual.imageSources,
      );
      await _guardarTodas(actuales);
    } catch (e) {
      throw StorageException(
        'No se pudo marcar la publicación como sincronizada',
        cause: e,
      );
    }
  }

  // Fix: soporte purga — elimina una publicación ya confirmada y fuera de retención.
  Future<void> eliminar(String id) async {
    try {
      final actuales = await _leerTodas();
      actuales.removeWhere((p) => p.id == id);
      await _guardarTodas(actuales);
    } catch (e) {
      throw StorageException(
        'No se pudo eliminar la publicación de seguimiento',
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
    // Fix: faltaba persistir syncedAt — se perdía apenas se releía la lista,
    // dejando la purga sin nada que borrar aunque marcarSincronizado corriera.
    'syncedAtIso': p.syncedAt?.toIso8601String(),
    'projectCode': p.projectCode,
    'remisionCode': p.remisionCode,
    // Fix: origen de cada foto (gallery/camera) alineado con rutasImagen.
    'imageSources': p.imageSources.map((source) => source.name).toList(),
  };

  PublicacionSeguimiento _fromJson(Map<String, dynamic> json) {
    final syncedIso = json['syncedAtIso'] as String?;
    return PublicacionSeguimiento(
      id: (json['id'] as String?) ?? '',
      texto: (json['texto'] as String?) ?? '',
      codigosRemision:
          (json['codigosRemision'] as List?)?.whereType<String>().toList() ??
          const [],
      fecha:
          DateTime.tryParse((json['fecha'] as String?) ?? '') ?? DateTime.now(),
      rutasImagen:
          (json['rutasImagen'] as List?)?.whereType<String>().toList() ??
          const [],
      syncedAt: syncedIso != null ? DateTime.tryParse(syncedIso) : null,
      projectCode: (json['projectCode'] as String?) ?? '',
      remisionCode: json['remisionCode'] as String?,
      imageSources:
          (json['imageSources'] as List?)
              ?.map((name) => SeguimientoImageSource.fromName('$name'))
              .toList() ??
          const [],
    );
  }

  Future<void> _guardarTodas(List<PublicacionSeguimiento> items) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(items.map(_toJson).toList());
    await prefs.setString(_key, encoded);
  }

  Future<Uint8List> leerImagenLocal(String ruta) async {
    try {
      return await File(ruta).readAsBytes();
    } catch (e) {
      throw StorageException(
        'No se pudo leer la imagen de seguimiento',
        cause: e,
      );
    }
  }
}
