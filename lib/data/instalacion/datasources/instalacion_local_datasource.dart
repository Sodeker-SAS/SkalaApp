import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/domian/entities/instalacion.dart';

class InstalacionLocalDatasource {
  String _keyPorcentaje(String obra) =>
      'instalacion_porcentaje_${obra.trim().toLowerCase()}';

  String _keyFechas(String obra) =>
      'instalacion_fechas_${obra.trim().toLowerCase()}';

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

      return Instalacion(
        obra: obra.trim(),
        porcentaje: porcentaje,
        fechasPasos: fechas,
      );
    } catch (e) {
      throw StorageException(
        'No se pudo leer la instalación',
        cause: e,
      );
    }
  }
}
