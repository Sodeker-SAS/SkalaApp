import 'package:shared_preferences/shared_preferences.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domain/entities/firma_digital.dart';
import 'package:skala/domain/entities/tipo_firma_remision.dart';

// Fix: firmas solo en memoria de sesión; se muestran en UI y al salir de la app se pierden.
class FirmaLocalDatasource {
  final Map<TipoFirmaRemision, FirmaDigital> _memoria = {};

  // Claves antiguas en SharedPreferences (ya no se usan para leer/guardar).
  static String _keyBase64(TipoFirmaRemision tipo) =>
      'firma_digital_png_${tipo.name}';
  static String _keyFecha(TipoFirmaRemision tipo) =>
      'firma_digital_fecha_${tipo.name}';
  static const _keyLegacyBase64 = 'firma_digital_png';
  static const _keyLegacyFecha = 'firma_digital_fecha';

  bool _prefsLimpiadas = false;

  Future<void> guardar(FirmaDigital firma, TipoFirmaRemision tipo) async {
    await _limpiarPrefsPersistidasUnaVez();
    _memoria[tipo] = firma;
  }

  Future<FirmaDigital?> obtener(TipoFirmaRemision tipo) async {
    await _limpiarPrefsPersistidasUnaVez();
    return _memoria[tipo];
  }

  // Fix: borra restos en disco para que no reaparezcan firmas de sesiones anteriores.
  Future<void> _limpiarPrefsPersistidasUnaVez() async {
    if (_prefsLimpiadas) return;
    _prefsLimpiadas = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      for (final tipo in TipoFirmaRemision.values) {
        await prefs.remove(_keyBase64(tipo));
        await prefs.remove(_keyFecha(tipo));
      }
      await prefs.remove(_keyLegacyBase64);
      await prefs.remove(_keyLegacyFecha);
    } catch (e) {
      AppLogger.instance.warning(
        'No se pudieron limpiar firmas persistidas antiguas: $e',
        tag: 'Firma',
      );
    }
  }
}
