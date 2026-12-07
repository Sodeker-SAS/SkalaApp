import 'package:skala/core/auth/ensure_remote_session.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/core/network/network_status.dart';
import 'package:skala/domain/repositories/obra_repository.dart';

/// Fix: al menú solo cachea obras; remisiones/detalle se precargan al abrir listado.
class SincronizarCacheLectura {
  SincronizarCacheLectura({
    required ObraRepository obras,
    required NetworkStatus network,
    required EnsureRemoteSession ensureSession,
    AppLogger? logger,
  }) : _obras = obras,
       _network = network,
       _ensureSession = ensureSession,
       _logger = logger ?? AppLogger.instance;

  final ObraRepository _obras;
  final NetworkStatus _network;
  final EnsureRemoteSession _ensureSession;
  final AppLogger _logger;

  Future<SyncCacheResult> call() async {
    if (!await _network.isOnline) {
      _logger.info('Sync lectura omitido: sin red', tag: 'SyncCache');
      return const SyncCacheResult(skipped: true);
    }
    // Fix: con red renovar token vencido antes de omitir sync.
    if (!await _ensureSession.ensureVigenteIfNeeded()) {
      _logger.info(
        'Sync lectura omitido: sesión no vigente tras renovar',
        tag: 'SyncCache',
      );
      return const SyncCacheResult(skipped: true);
    }

    _logger.info(
      'Iniciando sync lectura offline (solo obras)',
      tag: 'SyncCache',
    );

    final obras = await _obras.fetchObras();
    final sinConsecutivo = obras
        .where((o) => o.referencia.trim().isEmpty)
        .length;

    // Fix: no precargar remisiones/detalle aquí — evitaba 429 y jank al menú.
    _logger.info(
      'Sync lectura OK: obras=${obras.length}, sinConsecutivo=$sinConsecutivo '
      '(remisiones/detalle al abrir listado)',
      tag: 'SyncCache',
    );

    return SyncCacheResult(
      obras: obras.length,
      omitidasSinConsecutivo: sinConsecutivo,
    );
  }
}

class SyncCacheResult {
  const SyncCacheResult({
    this.skipped = false,
    this.obras = 0,
    this.remisiones = 0,
    this.detalles = 0,
    this.omitidasSinConsecutivo = 0,
  });

  final bool skipped;
  final int obras;
  final int remisiones;
  final int detalles;
  final int omitidasSinConsecutivo;
}
