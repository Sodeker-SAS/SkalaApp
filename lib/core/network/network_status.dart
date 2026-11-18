import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/core/network/internet_reachability.dart';

// Fix: detección de red estilo SicotApp (NetworkStatus); lecturas offline sin HTTP.
class NetworkStatus {
  NetworkStatus({
    Connectivity? connectivity,
    InternetReachability? reachability,
    AppLogger? logger,
  })  : _connectivity = connectivity ?? Connectivity(),
        _reachability = reachability ?? InternetReachability(),
        _logger = logger ?? AppLogger.instance;

  final Connectivity _connectivity;
  final InternetReachability _reachability;
  final AppLogger _logger;

  /// Online = hay interfaz distinta de [ConnectivityResult.none] Y salida real
  /// a internet (una SIM sin datos ya no cuenta como online).
  Future<bool> get isOnline => _checkOnline();

  /// Fix: fuerza verificación real (sin cache); para rechequeo periódico.
  Future<bool> recheckOnline() => _checkOnline(forceRefresh: true);

  Future<bool> _checkOnline({bool forceRefresh = false}) async {
    try {
      final results = await _connectivity.checkConnectivity();
      return await _resolveOnline(results, forceRefresh: forceRefresh);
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
  Stream<bool> get onOnlineChanged => _connectivity.onConnectivityChanged
      .asyncMap((results) => _resolveOnline(results, forceRefresh: true));

  Future<bool> _resolveOnline(
    List<ConnectivityResult> results, {
    bool forceRefresh = false,
  }) async {
    final hasInterface = results.any((r) => r != ConnectivityResult.none);
    final online = hasInterface &&
        await _reachability.hasInternet(forceRefresh: forceRefresh);
    _logger.info(
      'Conectividad: $results → interfaz=$hasInterface, online=$online',
      tag: 'NetworkStatus',
    );
    return online;
  }
}
