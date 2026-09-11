import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/domian/entities/instalacion.dart';

class InstalacionLocalDatasource {
  static const _prefijoPorcentaje = 'instalacion_porcentaje_';

  String _keyPorcentaje(String obra) =>
      '$_prefijoPorcentaje${obra.trim().toLowerCase()}';

  String _keyFechas(String obra) =>
      'instalacion_fechas_${obra.trim().toLowerCase()}';

  // Fix: fecha en que el API confirmó el porcentaje (soporte purga 7 días).
  String _keySyncedAt(String obra) =>
      'instalacion_synced_at_${obra.trim().toLowerCase()}';

  Future<void> guardar(Instalacion instalacion) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble(
        _keyPorcentaje(instalacion.obra),
        instalacion.porcentaje,
      );
      // Fix: persistir fecha/hora de cada paso registrado para mostrarla al reabrir.
      final millis = instalacion.fechasPasos
          .map((fecha) => fecha?.millisecondsSinceEpoch)
          .toList();
      await prefs.setString(_keyFechas(instalacion.obra), jsonEncode(millis));
    } catch (e) {
      throw StorageException(
        'No se pudo guardar la instalación',
        cause: e,
      );
    }
  }

  Future<Instalacion?> leer(String obra) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final porcentaje = prefs.getDouble(_keyPorcentaje(obra));
      if (porcentaje == null) return null;

      final fechas = <DateTime?>[];
      final raw = prefs.getString(_keyFechas(obra));
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          for (final item in decoded) {
            if (item is int) {
              fechas.add(DateTime.fromMillisecondsSinceEpoch(item));
            } else {
              fechas.add(null);
            }
          }
        }
      }

      final syncedRaw = prefs.getString(_keySyncedAt(obra));
      final syncedAt = syncedRaw != null ? DateTime.tryParse(syncedRaw) : null;

      return Instalacion(
        obra: obra.trim(),
        porcentaje: porcentaje,
        fechasPasos: fechas,
        syncedAt: syncedAt,
      );
    } catch (e) {
      throw StorageException(
        'No se pudo leer la instalación',
        cause: e,
      );
    }
  }

  /// Fix: marca cuándo el API confirmó este porcentaje (envío directo o flush).
  Future<void> marcarSincronizado(String obra) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _keySyncedAt(obra),
        DateTime.now().toIso8601String(),
      );
    } catch (e) {
      throw StorageException(
        'No se pudo marcar la instalación como sincronizada',
        cause: e,
      );
    }
  }

  /// Fix: no hay índice separado; se listan por prefijo de clave en prefs.
  Future<List<String>> listarObrasGuardadas() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs
          .getKeys()
          .where((k) => k.startsWith(_prefijoPorcentaje))
          .map((k) => k.substring(_prefijoPorcentaje.length))
          .toList();
    } catch (e) {
      throw StorageException(
        'No se pudo listar instalaciones guardadas',
        cause: e,
      );
    }
  }

  Future<void> eliminar(String obra) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_keyPorcentaje(obra));
      await prefs.remove(_keyFechas(obra));
      await prefs.remove(_keySyncedAt(obra));
    } catch (e) {
      throw StorageException(
        'No se pudo eliminar la instalación',
        cause: e,
      );
    }
  }
}
