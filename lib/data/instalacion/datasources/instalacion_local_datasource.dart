import 'package:shared_preferences/shared_preferences.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/domian/entities/instalacion.dart';

class InstalacionLocalDatasource {
  String _keyPorcentaje(String obra) =>
      'instalacion_porcentaje_${obra.trim().toLowerCase()}';

  Future<void> guardar(Instalacion instalacion) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble(
        _keyPorcentaje(instalacion.obra),
        instalacion.porcentaje,
      );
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
      return Instalacion(obra: obra.trim(), porcentaje: porcentaje);
    } catch (e) {
      throw StorageException(
        'No se pudo leer la instalación',
        cause: e,
      );
    }
  }
}
