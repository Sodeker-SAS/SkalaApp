import 'package:shared_preferences/shared_preferences.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';

// Fix: el logout solo limpiaba SQLite y secure storage; los datos del usuario
// guardados en SharedPreferences (cola, NC, seguimiento, instalación, recepción,
// firmas sincronizadas) quedaban visibles para el siguiente usuario del equipo.
// Solo se llama con la cola de pendientes vacía (ver CerrarSesionUseCase).
class LocalUserDataCleaner {
  LocalUserDataCleaner({AppLogger? logger})
    : _logger = logger ?? AppLogger.instance;

  final AppLogger _logger;

  // Deben coincidir con las claves de cada *_local_datasource.dart de data/.
  static const _exactKeys = {
    'pending_sync_queue_v1',
    'noconformidades_registradas',
    'seguimiento_publicaciones',
  };

  static const _keyPrefixes = [
    'firma_sync_',
    'firma_digital_',
    'instalacion_porcentaje_',
    'instalacion_fechas_',
    'instalacion_synced_at_',
    'recepcion_etiquetas_',
    'recepcion_observacion_',
    'recepcion_synced_at_',
  ];

  Future<void> clear() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final keys = prefs.getKeys().where(_isUserData).toList();
      for (final key in keys) {
        await prefs.remove(key);
      }
      _logger.info(
        'Datos locales de usuario limpiados (${keys.length} claves)',
        tag: 'Logout',
      );
    } catch (e, st) {
      _logger.error(
        'No se pudieron limpiar los datos locales de usuario',
        error: e,
        stackTrace: st,
        tag: 'Logout',
      );
      throw StorageException(
        'No se pudieron limpiar los datos locales',
        cause: e,
      );
    }
  }

  bool _isUserData(String key) =>
      _exactKeys.contains(key) || _keyPrefixes.any(key.startsWith);
}
