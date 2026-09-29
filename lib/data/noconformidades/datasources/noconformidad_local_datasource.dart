import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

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

  Future<void> guardar(Noconformidad item) async {
    try {
      final actuales = await fetchAll();
      final sinDuplicado = actuales.where((n) => n.op != item.op).toList();
      sinDuplicado.add(item);

      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(sinDuplicado.map(_toJson).toList());
      await prefs.setString(_key, encoded);
    } catch (e) {
      throw StorageException('No se pudo guardar la no conformidad', cause: e);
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
    'codigoRemision': n.codigoRemision,
    'consecutivoObra': n.consecutivoObra,
    'productionOrder': n.productionOrder,
    'piece': n.piece,
    if (n.registeredAt != null)
      'registeredAt': n.registeredAt!.toIso8601String(),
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
      codigoRemision: (json['codigoRemision'] as String?) ?? '',
      consecutivoObra: (json['consecutivoObra'] as String?) ?? '',
      productionOrder: (json['productionOrder'] as String?) ?? '',
      piece: (json['piece'] as num?)?.toInt() ?? 1,
      registeredAt: DateTime.tryParse(json['registeredAt'] as String? ?? ''),
    );
  }

  Future<void> marcarSincronizado(String op) async {
    try {
      final actuales = await fetchAll();
      final index = actuales.indexWhere((n) => n.op == op);
      if (index == -1) return;
      final actual = actuales[index];
      actuales[index] = Noconformidad(
        id: actual.id,
        referencia: actual.referencia,
        descripcion: actual.descripcion,
        detalle: actual.detalle,
        estado: actual.estado,
        op: actual.op,
        articulos: actual.articulos,
        observacion: actual.observacion,
        imagenPaths: actual.imagenPaths,
        syncedAt: DateTime.now(),
        codigoRemision: actual.codigoRemision,
        consecutivoObra: actual.consecutivoObra,
        productionOrder: actual.productionOrder,
        piece: actual.piece,
        registeredAt: actual.registeredAt,
      );
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, jsonEncode(actuales.map(_toJson).toList()));
    } catch (e) {
      throw StorageException(
        'No se pudo marcar la no conformidad como sincronizada',
        cause: e,
      );
    }
  }

  Future<void> eliminar(String op) async {
    try {
      final actuales = await fetchAll();
      final restantes = actuales.where((n) => n.op != op).toList();
      if (restantes.length == actuales.length) return;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, jsonEncode(restantes.map(_toJson).toList()));
    } catch (e) {
      throw StorageException('No se pudo eliminar la no conformidad', cause: e);
    }
  }

  Future<Uint8List> leerImagenLocal(String ruta) async {
    try {
      return await File(ruta).readAsBytes();
    } catch (e) {
      throw StorageException(
        'No se pudo leer la imagen de la no conformidad',
        cause: e,
      );
    }
  }
}
