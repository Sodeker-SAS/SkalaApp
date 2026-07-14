import 'package:shared_preferences/shared_preferences.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/domian/entities/firma_digital.dart';
import 'package:skala/domian/entities/tipo_firma_remision.dart';

class FirmaLocalDatasource {
  // Fix: claves por tipo; permite 1.ª firma → transportado y 2.ª → recibido.
  static String _keyBase64(TipoFirmaRemision tipo) =>
      'firma_digital_png_${tipo.name}';
  static String _keyFecha(TipoFirmaRemision tipo) =>
      'firma_digital_fecha_${tipo.name}';

  // Claves legacy (una sola firma) → se leen como transportadoPor.
  static const _keyLegacyBase64 = 'firma_digital_png';
  static const _keyLegacyFecha = 'firma_digital_fecha';

  Future<void> guardar(FirmaDigital firma, TipoFirmaRemision tipo) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyBase64(tipo), firma.base64Png);
      await prefs.setString(_keyFecha(tipo), firma.fecha.toIso8601String());
    } catch (e) {
      throw StorageException('No se pudo guardar la firma', cause: e);
    }
  }

  Future<FirmaDigital?> obtener(TipoFirmaRemision tipo) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final firma = _leerDePrefs(
        prefs,
        keyBase64: _keyBase64(tipo),
        keyFecha: _keyFecha(tipo),
      );
      if (firma != null) return firma;

      // Fix: si aún hay firma única antigua, tratarla como TRANSPORTADO POR.
      if (tipo == TipoFirmaRemision.transportadoPor) {
        return _leerDePrefs(
          prefs,
          keyBase64: _keyLegacyBase64,
          keyFecha: _keyLegacyFecha,
        );
      }
      return null;
    } catch (e) {
      throw StorageException('No se pudo leer la firma guardada', cause: e);
    }
  }

  FirmaDigital? _leerDePrefs(
    SharedPreferences prefs, {
    required String keyBase64,
    required String keyFecha,
  }) {
    final base64Png = prefs.getString(keyBase64);
    final fechaIso = prefs.getString(keyFecha);
    if (base64Png == null ||
        base64Png.isEmpty ||
        fechaIso == null ||
        fechaIso.isEmpty) {
      return null;
    }
    final fecha = DateTime.tryParse(fechaIso);
    if (fecha == null) return null;
    return FirmaDigital(base64Png: base64Png, fecha: fecha);
  }
}
