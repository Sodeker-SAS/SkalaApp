import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/domian/entities/etiqueta_recepcion.dart';
import 'package:skala/domian/entities/recepcion_registrada.dart';

class RecepcionLocalDatasource {
  static const _prefijo = 'recepcion_etiquetas_';

  String _keyEtiquetas(String codigo) =>
      '$_prefijo${codigo.trim().toLowerCase()}';
  String _keyObservacion(String codigo) =>
      'recepcion_observacion_${codigo.trim().toLowerCase()}';
  String _keySyncedAt(String codigo) =>
      'recepcion_synced_at_${codigo.trim().toLowerCase()}';

  Future<void> guardar(RecepcionRegistrada recepcion) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final codigo = recepcion.codigoRemision;
      final encoded = jsonEncode(
        recepcion.etiquetas
            .map(
              (e) => {
                'codigo_producto': e.codigoProducto,
                'cantidad_recibida': e.cantidadRecibida,
              },
            )
            .toList(),
      );
      await prefs.setString(_keyEtiquetas(codigo), encoded);
      await prefs.setString(_keyObservacion(codigo), recepcion.observacion);
    } catch (e) {
      throw StorageException('No se pudo guardar la recepción', cause: e);
    }
  }

  Future<RecepcionRegistrada?> leer(String codigoRemision) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_keyEtiquetas(codigoRemision));
      if (raw == null || raw.isEmpty) return null;

      final decoded = jsonDecode(raw);
      final etiquetas = decoded is List
          ? decoded
                .whereType<Map>()
                .map(
                  (e) => EtiquetaRecepcion(
                    codigoProducto: (e['codigo_producto'] as String? ?? ''),
                    cantidadRecibida:
                        (e['cantidad_recibida'] as num?)?.toInt() ?? 0,
                  ),
                )
                .toList()
          : <EtiquetaRecepcion>[];

      final syncedRaw = prefs.getString(_keySyncedAt(codigoRemision));
      return RecepcionRegistrada(
        codigoRemision: codigoRemision.trim(),
        etiquetas: etiquetas,
        observacion: prefs.getString(_keyObservacion(codigoRemision)) ?? '',
        syncedAt: syncedRaw != null ? DateTime.tryParse(syncedRaw) : null,
      );
    } catch (e) {
      throw StorageException('No se pudo leer la recepción', cause: e);
    }
  }

  Future<void> marcarSincronizado(String codigoRemision) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _keySyncedAt(codigoRemision),
        DateTime.now().toIso8601String(),
      );
    } catch (e) {
      throw StorageException(
        'No se pudo marcar la recepción como sincronizada',
        cause: e,
      );
    }
  }

  Future<List<String>> listarRemisionesGuardadas() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs
          .getKeys()
          .where((k) => k.startsWith(_prefijo))
          .map((k) => k.substring(_prefijo.length))
          .toList();
    } catch (e) {
      throw StorageException(
        'No se pudo listar recepciones guardadas',
        cause: e,
      );
    }
  }

  Future<void> eliminar(String codigoRemision) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_keyEtiquetas(codigoRemision));
      await prefs.remove(_keyObservacion(codigoRemision));
      await prefs.remove(_keySyncedAt(codigoRemision));
    } catch (e) {
      throw StorageException('No se pudo eliminar la recepción', cause: e);
    }
  }
}
