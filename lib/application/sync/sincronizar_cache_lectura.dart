import 'package:skala/core/auth/auth_session_store.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/core/network/network_status.dart';
import 'package:skala/domian/repositories/detalles_remision/detalles_remision_general_repository.dart';
import 'package:skala/domian/repositories/obra_repository.dart';
import 'package:skala/domian/repositories/remision_repository.dart';

/// Fix: precarga offline al entrar — obras + remisiones + detalle → SQLite.
class SincronizarCacheLectura {
  SincronizarCacheLectura({
    required ObraRepository obras,
    required RemisionRepository remisiones,
    required DetalleRemisionGeneralRepository detalleGeneral,
    required NetworkStatus network,
    required AuthSessionStore sessionStore,
    AppLogger? logger,
  }) : _obras = obras,
       _remisiones = remisiones,
       _detalleGeneral = detalleGeneral,
       _network = network,
       _sessionStore = sessionStore,
       _logger = logger ?? AppLogger.instance;

  final ObraRepository _obras;
  final RemisionRepository _remisiones;
  final DetalleRemisionGeneralRepository _detalleGeneral;
  final NetworkStatus _network;
  final AuthSessionStore _sessionStore;
  final AppLogger _logger;

  Future<SyncCacheResult> call() async {
    if (!await _network.isOnline) {
      _logger.info('Sync lectura omitido: sin red', tag: 'SyncCache');
      return const SyncCacheResult(skipped: true);
    }
    if (!_sessionStore.sesionVigente) {
      _logger.info('Sync lectura omitido: sesión no vigente', tag: 'SyncCache');
      return const SyncCacheResult(skipped: true);
    }

    _logger.info('Iniciando sync lectura offline', tag: 'SyncCache');

    final obras = await _obras.fetchObras();
    var remisionesOk = 0;
    var detallesOk = 0;
    var omitidasSinConsecutivo = 0;

    for (final obra in obras) {
      final consecutivoObra = obra.referencia.trim();
      if (consecutivoObra.isEmpty) {
        omitidasSinConsecutivo++;
        continue;
      }

      try {
        final remisiones = await _remisiones.fetchRemisiones(
          consecutivoObra: consecutivoObra,
        );
        remisionesOk += remisiones.length;

        for (final remision in remisiones) {
          final codigo = remision.codigoRemision.trim();
          if (codigo.isEmpty) continue;
          try {
            // Fix: el repo/cache de detalle ya persiste en SQLite.
            await _detalleGeneral.fetchDetalleRemisionGeneral(
              consecutivo: codigo,
            );
            detallesOk++;
          } on AppException catch (e, st) {
            _logger.warning('Detalle omitido $codigo: $e', tag: 'SyncCache');
            _logger.error(
              'Sync detalle',
              error: e,
              stackTrace: st,
              tag: 'SyncCache',
            );
          }
        }
      } on AppException catch (e, st) {
        _logger.warning(
          'Remisiones omitidas obra=$consecutivoObra: $e',
          tag: 'SyncCache',
        );
        _logger.error(
          'Sync remisiones',
          error: e,
          stackTrace: st,
          tag: 'SyncCache',
        );
      }
    }

    _logger.info(
      'Sync lectura OK: obras=${obras.length}, '
      'sinConsecutivo=$omitidasSinConsecutivo, '
      'remisiones=$remisionesOk, detalles=$detallesOk',
      tag: 'SyncCache',
    );

    return SyncCacheResult(
      obras: obras.length,
      remisiones: remisionesOk,
      detalles: detallesOk,
      omitidasSinConsecutivo: omitidasSinConsecutivo,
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
