import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/domain/entities/estado_noconformidad.dart';
import 'package:skala/domain/entities/noconformidad/noconformidad.dart';

class NoconformidadLocalDatasource {
  static const String _key = 'noconformidades_registradas';

  Future<List<Noconformidad>> fetchAll() async {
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
      throw StorageException('No se pudo leer no conformidades', cause: e);
    }
  }

  // Fix: persistencia local de NC (faltaba; el repo ya lo invocaba).
  Future<void> guardar(Noconformidad item) async {
    try {
      final actuales = await fetchAll();
      // Fix: una NC activa por op — mismo criterio que valida el controller.
      final sinDuplicado = actuales.where((n) => n.op != item.op).toList();
      sinDuplicado.add(item);

      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(sinDuplicado.map(_toJson).toList());
      await prefs.setString(_key, encoded);
    } catch (e) {
      throw StorageException(
        'No se pudo guardar la no conformidad',
        cause: e,
      );
    }
  }

  Map<String, dynamic> _toJson(Noconformidad n) => {
        'id': n.id,
        'referencia': n.referencia,
        'descripcion': n.descripcion,
        'detalle': n.detalle,
        'estadoCode': n.estado.code,
        'op': n.op,
        'articulos': n.articulos,
        'observacion': n.observacion,
        'imagenPaths': n.imagenPaths,
      };

  Noconformidad _fromJson(Map<String, dynamic> json) {
    return Noconformidad(
      id: (json['id'] as String?) ?? '',
      referencia: (json['referencia'] as String?) ?? '',
      descripcion: (json['descripcion'] as String?) ?? '',
      detalle: (json['detalle'] as String?) ?? '',
      estado: EstadoNoconformidad.fromCode(
        (json['estadoCode'] as int?) ?? EstadoNoconformidad.noResuelto.code,
      ),
      op: (json['op'] as String?) ?? '',
      articulos: (json['articulos'] as String?) ?? '',
      observacion: (json['observacion'] as String?) ?? '',
      imagenPaths:
          (json['imagenPaths'] as List?)?.whereType<String>().toList() ??
              const [],
    );
  }
}
