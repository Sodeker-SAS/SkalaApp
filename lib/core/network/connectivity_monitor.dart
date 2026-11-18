import 'dart:async';

import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/core/network/connection_link_status.dart';
import 'package:skala/core/network/network_status.dart';
import 'package:skala/core/network/offline_mode_store.dart';

/// Fix: escucha red y actualiza OfflineModeStore; dispara flush al recuperar.
class ConnectivityMonitor {
  ConnectivityMonitor({
    required NetworkStatus network,
    required OfflineModeStore offlineStore,
    required Future<void> Function() onBecameOnline,
    Duration recheckInterval = const Duration(seconds: 20),
    AppLogger? logger,
  })  : _network = network,
        _offlineStore = offlineStore,
        _onBecameOnline = onBecameOnline,
        _recheckInterval = recheckInterval,
        _logger = logger ?? AppLogger.instance;

  final NetworkStatus _network;
  final OfflineModeStore _offlineStore;
  final Future<void> Function() _onBecameOnline;
  // Fix: si la SIM/Wi‑Fi recupera internet sin cambiar de interfaz no llega
  // evento de connectivity_plus; se reverifica periódicamente mientras offline.
  final Duration _recheckInterval;
  final AppLogger _logger;

  StreamSubscription<bool>? _subscription;
  Timer? _recheckTimer;
  // Fix: arrancaba en true, así que si la app abría ya conectada nunca veía
  // la transición offline→online y el flush inicial no se disparaba. Al
  // nacer en false, el primer _apply(true) de start() cuenta como "recuperó
  // conexión" y sí flushea lo que quedó pendiente de una sesión offline previa.
  bool _wasOnline = false;
  bool _flushing = false;

  Future<void> start() async {
    await _subscription?.cancel();
    final online = await _network.recheckOnline();
    _apply(online);
    _subscription = _network.onOnlineChanged.listen(_apply);
    _logger.info('ConnectivityMonitor iniciado', tag: 'Connectivity');
  }

  Future<void> stop() async {
    await _subscription?.cancel();
    _subscription = null;
    _stopRecheck();
  }

  void _apply(bool online) {
    _offlineStore.setLinkStatus(
      online ? ConnectionLinkStatus.online : ConnectionLinkStatus.offline,
    );
    if (online && !_wasOnline) {
      unawaited(_flushSafe());
    }
    _wasOnline = online;
    if (online) {
      _stopRecheck();
    } else {
      _startRecheck();
    }
  }

  void _startRecheck() {
    if (_recheckTimer != null) return;
    _recheckTimer = Timer.periodic(_recheckInterval, (_) async {
      final online = await _network.recheckOnline();
      // Fix: stop() pudo cancelar el timer mientras se verificaba.
      if (_recheckTimer == null) return;
      if (online) _apply(true);
    });
  }

  void _stopRecheck() {
    _recheckTimer?.cancel();
    _recheckTimer = null;
  }

  Future<void> _flushSafe() async {
    if (_flushing) return;
    _flushing = true;
    try {
      await _onBecameOnline();
    } catch (e, st) {
      _logger.error(
        'Flush pendientes falló',
        error: e,
        stackTrace: st,
        tag: 'Connectivity',
      );
    } finally {
      _flushing = false;
    }
  }
}
