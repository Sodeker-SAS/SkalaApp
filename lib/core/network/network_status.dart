import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:skala/core/logging/app_logger.dart';

// Fix: detección de red estilo SicotApp (NetworkStatus); lecturas offline sin HTTP.
class NetworkStatus {
  NetworkStatus({
    Connectivity? connectivity,
    AppLogger? logger,
  })  : _connectivity = connectivity ?? Connectivity(),
        _logger = logger ?? AppLogger.instance;

  final Connectivity _connectivity;
  final AppLogger _logger;

  /// Online = cualquier interfaz distinta de [ConnectivityResult.none].
  Future<bool> get isOnline async {
    try {
      final results = await _connectivity.checkConnectivity();
      return _isOnlineResults(results);
    } catch (e, st) {
      // Fix: si falla el plugin, asumir online y dejar que HTTP falle al cache.
      _logger.warning(
        'No se pudo leer conectividad; se asume online: $e',
        tag: 'NetworkStatus',
      );
      _logger.error(
        'NetworkStatus',
        error: e,
        stackTrace: st,
        tag: 'NetworkStatus',
      );
      return true;
    }
  }

  /// Fix: stream para icono en vivo; no hace HTTP ni toca SQLite.
  Stream<bool> get onOnlineChanged =>
      _connectivity.onConnectivityChanged.map(_isOnlineResults);

  bool _isOnlineResults(List<ConnectivityResult> results) {
    final online = results.any((r) => r != ConnectivityResult.none);
    _logger.info(
      'Conectividad: $results → online=$online',
      tag: 'NetworkStatus',
    );
    return online;
  }
}
