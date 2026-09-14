import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/domain/entities/firma_registrada.dart';
import 'package:skala/domain/entities/tipo_firma_remision.dart';

class FirmaSyncLocalDatasource {
  static const _prefijo = 'firma_sync_';

  String _key(String codigoRemision, TipoFirmaRemision tipo) =>
      '$_prefijo${codigoRemision.trim().toLowerCase()}_${tipo.name}';

  Future<void> guardar(FirmaRegistrada firma) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode({
        'codigoRemision': firma.codigoRemision,
        'tipo': firma.tipo.name,
        'firmaB64': firma.firmaB64,
        'fechaIso': firma.fecha.toIso8601String(),
        'syncedAtIso': firma.syncedAt?.toIso8601String(),
      });
      await prefs.setString(_key(firma.codigoRemision, firma.tipo), encoded);
    } catch (e) {
      throw StorageException('No se pudo guardar la firma', cause: e);
    }
  }

  Future<void> marcarSincronizado(
    String codigoRemision,
    TipoFirmaRemision tipo,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = _key(codigoRemision, tipo);
      final raw = prefs.getString(key);
      if (raw == null) return;
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      decoded['syncedAtIso'] = DateTime.now().toIso8601String();
      await prefs.setString(key, jsonEncode(decoded));
    } catch (e) {
      throw StorageException(
        'No se pudo marcar la firma como sincronizada',
        cause: e,
      );
    }
  }

  Future<List<FirmaRegistrada>> listar() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final result = <FirmaRegistrada>[];
      for (final key in prefs.getKeys().where((k) => k.startsWith(_prefijo))) {
        final raw = prefs.getString(key);
        if (raw == null) continue;
        final decoded = jsonDecode(raw);
        if (decoded is! Map) continue;

        final tipo = _tipoFromName(decoded['tipo'] as String?);
        if (tipo == null) continue;

        final fechaIso = decoded['fechaIso'] as String?;
        final syncedIso = decoded['syncedAtIso'] as String?;
        result.add(
          FirmaRegistrada(
            codigoRemision: (decoded['codigoRemision'] as String?) ?? '',
            tipo: tipo,
            firmaB64: (decoded['firmaB64'] as String?) ?? '',
            fecha: fechaIso != null
                ? (DateTime.tryParse(fechaIso) ?? DateTime.now())
                : DateTime.now(),
            syncedAt: syncedIso != null ? DateTime.tryParse(syncedIso) : null,
          ),
        );
      }
      return result;
    } catch (e) {
      throw StorageException('No se pudo listar firmas guardadas', cause: e);
    }
  }

  Future<void> eliminar(String codigoRemision, TipoFirmaRemision tipo) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_key(codigoRemision, tipo));
    } catch (e) {
      throw StorageException('No se pudo eliminar la firma', cause: e);
    }
  }

  // Fix: sin extensión byName para no depender de que el nombre exista.
  TipoFirmaRemision? _tipoFromName(String? name) {
    for (final tipo in TipoFirmaRemision.values) {
      if (tipo.name == name) return tipo;
    }
    return null;
  }
}
