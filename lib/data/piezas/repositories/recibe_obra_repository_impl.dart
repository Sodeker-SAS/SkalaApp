import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/core/network/network_status.dart';
import 'package:skala/data/obras/datasources/recepcion_local_datasource.dart';
import 'package:skala/data/piezas/datasources/recibe_obra_remote_datasource.dart';
import 'package:skala/domain/entities/etiqueta_recepcion.dart';
import 'package:skala/domain/entities/recepcion_pieza.dart';
import 'package:skala/domain/entities/recepcion_registrada.dart';
import 'package:skala/domain/repositories/pending_sync_repository.dart';
import 'package:skala/domain/repositories/recibe_obra_repository.dart';

// Fix: mismo patrón offline-first que la recepción anterior: guarda local
// (RECIBIDO por OP + pieza para lock/reapertura), envía o encola si no hay red.
class RecibeObraRepositoryImpl implements RecibeObraRepository {
  RecibeObraRepositoryImpl(
    this._remote, {
    RecepcionLocalDatasource? local,
    NetworkStatus? network,
    PendingSyncRepository? pending,
    AppLogger? logger,
  }) : _local = local,
       _network = network,
       _pending = pending,
       _logger = logger ?? AppLogger.instance;

  static const _tag = 'RecibeObra';

  final RecibeObraRemoteDatasource _remote;
  final RecepcionLocalDatasource? _local;
  final NetworkStatus? _network;
  final PendingSyncRepository? _pending;
  final AppLogger _logger;

  @override
  Future<void> enviarRecepcion({
    required String codigoRemision,
    required List<RecepcionPieza> piezas,
    String observacion = '',
  }) async {
    final local = _local;
    if (local != null) {
      // Fix: la tabla local guarda OP + pieza en codigo_producto (clave de RECIBIDO).
      await local.guardar(
        RecepcionRegistrada(
          codigoRemision: codigoRemision,
          etiquetas: piezas
              .map(
                (p) => EtiquetaRecepcion(
                  codigoProducto: p.receptionKey,
                  cantidadRecibida: p.receivedQuantity,
                ),
              )
              .toList(),
          observacion: observacion,
        ),
      );
    }

    final network = _network;
    final pending = _pending;
    if (network != null && pending != null && !await network.isOnline) {
      await _enqueue(pending, codigoRemision, piezas, observacion);
      return;
    }

    try {
      await _remote.enviarRecepcion(piezas);
      await _markSynced(codigoRemision);
      _logger.info(
        'Recepción $codigoRemision enviada (${piezas.length} piezas)',
        tag: _tag,
      );
    } on NetworkException catch (e) {
      if (pending == null) rethrow;
      _logger.warning('Recepción falló por red; encolando: $e', tag: _tag);
      await _enqueue(pending, codigoRemision, piezas, observacion);
    }
  }

  Future<void> _markSynced(String codigoRemision) async {
    try {
      await _local?.marcarSincronizado(codigoRemision);
    } on StorageException catch (e, st) {
      _logger.error(
        'Recepción enviada; no se pudo marcar sincronizada',
        error: e,
        stackTrace: st,
        tag: _tag,
      );
    }
  }

  Future<void> _enqueue(
    PendingSyncRepository pending,
    String codigoRemision,
    List<RecepcionPieza> piezas,
    String observacion,
  ) async {
    final code = codigoRemision.trim();
    await pending.enqueue(
      PendingSyncEntry(
        id: 'recibe_obra_$code',
        type: PendingSyncEntry.typeRecibeObra,
        payload: {
          'codigoRemision': code,
          // Fix: el flush vuelve a guardar local; no perder la observación.
          if (observacion.trim().isNotEmpty) 'observacion': observacion.trim(),
          'piezas': piezas
              .map(
                (p) => {
                  'orden_produccion': p.productionOrder,
                  'pieza': p.piece,
                  'cantidad_recibida': p.receivedQuantity,
                },
              )
              .toList(),
        },
        createdAtIso: DateTime.now().toIso8601String(),
      ),
    );
    _logger.info('Recepción $code guardada en cola local', tag: _tag);
  }
}
