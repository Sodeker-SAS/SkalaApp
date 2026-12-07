import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domain/repositories/sesion_local_repository.dart';

// Fix: en iOS el Keychain sobrevive a desinstalar la app; al reinstalar se
// restauraba la sesión anterior sin pedir login. SharedPreferences y SQLite sí
// se borran al desinstalar, así que su ausencia indica instalación nueva.
class ReinstallSessionCleaner {
  ReinstallSessionCleaner(this._sessionRepository, {AppLogger? logger})
    : _logger = logger ?? AppLogger.instance;

  final SesionLocalRepository _sessionRepository;
  final AppLogger _logger;

  static const _installMarkerKey = 'install_marker';
  static const _databaseName = 'skala.db';
  static const _timeout = Duration(seconds: 8);

  // Debe llamarse en el arranque antes de abrir SQLite o escribir prefs;
  // si no, una reinstalación se confundiría con una actualización.
  Future<void> run() async {
    try {
      await _run().timeout(_timeout);
    } catch (e, st) {
      // Nunca bloquea el arranque: ante cualquier fallo se sigue igual que antes.
      _logger.error(
        'No se pudo verificar si es una reinstalación',
        error: e,
        stackTrace: st,
        tag: 'ReinstallSessionCleaner',
      );
    }
  }

  Future<void> _run() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_installMarkerKey) == true) return;

    final isFreshInstall =
        prefs.getKeys().isEmpty && !await _databaseExists();
    if (isFreshInstall) {
      await _sessionRepository.limpiarSesion();
      _logger.info(
        'Instalación nueva: sesión previa del Keychain eliminada',
        tag: 'ReinstallSessionCleaner',
      );
    }
    // Instalación existente (actualización): solo se marca, sin cerrar sesión.
    await prefs.setBool(_installMarkerKey, true);
  }

  Future<bool> _databaseExists() async {
    final dbPath = await getDatabasesPath();
    return databaseExists(p.join(dbPath, _databaseName));
  }
}
