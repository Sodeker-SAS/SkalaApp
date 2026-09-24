import 'dart:io';

import 'package:skala/core/config/app_env.dart';
import 'package:skala/core/logging/app_logger.dart';

// Fix: connectivity_plus solo informa la interfaz (wifi/mobile); una SIM sin
// datos o un Wi‑Fi sin salida se veían "online". Aquí se verifica salida real
// abriendo un socket TCP al host del backend (sin HTTP ni SQLite).
class InternetReachability {
  InternetReachability({
    Duration timeout = const Duration(seconds: 3),
    Duration cacheTtl = const Duration(seconds: 10),
    AppLogger? logger,
  })  : _timeout = timeout,
        _cacheTtl = cacheTtl,
        _logger = logger ?? AppLogger.instance;

  final Duration _timeout;
  // Fix: los repos consultan isOnline antes de cada llamada; el cache corto
  // evita abrir un socket por cada una.
  final Duration _cacheTtl;
  final AppLogger _logger;

  bool? _lastResult;
  DateTime? _lastCheckedAt;

  Future<bool> hasInternet({bool forceRefresh = false}) async {
    final lastResult = _lastResult;
    final lastCheckedAt = _lastCheckedAt;
    if (!forceRefresh &&
        lastResult != null &&
        lastCheckedAt != null &&
        DateTime.now().difference(lastCheckedAt) < _cacheTtl) {
      return lastResult;
    }
    final result = await _probe();
    _lastResult = result;
    _lastCheckedAt = DateTime.now();
    return result;
  }

  Future<bool> _probe() async {
    final Uri target;
    try {
      target = Uri.parse(AppEnv.hostApp);
    } catch (e) {
      // Fix: sin HOST_APP válido no se puede verificar; no bloquear la app.
      _logger.warning(
        'HOST_APP inválido; se omite verificación de internet: $e',
        tag: 'InternetReachability',
      );
      return true;
    }
    if (target.host.isEmpty) return true;

    Socket? socket;
    try {
      // Fix: el operador acepta TCP sin datos y corta en el handshake TLS;
      // con https se exige handshake completo para contar como online.
      socket = target.scheme == 'https'
          ? await SecureSocket.connect(
              target.host,
              target.port,
              timeout: _timeout,
            )
          : await Socket.connect(target.host, target.port, timeout: _timeout);
      return true;
    } catch (e) {
      _logger.info(
        'Sin salida a internet (${target.host}:${target.port}): $e',
        tag: 'InternetReachability',
      );
      return false;
    } finally {
      socket?.destroy();
    }
  }
}
