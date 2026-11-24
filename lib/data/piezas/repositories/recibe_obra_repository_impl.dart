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
      await _saveLocal(local, codigoRemision, piezas, observacion);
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
    } on AppException catch (e, st) {
      // Fix: cualquier rechazo (red, 401, 422…) se encola y se reintenta solo
      // (resume, conectividad, WorkManager); antes solo red, y con 401/422 la
      // recepción quedaba en local sin cola ni reintento.
      if (pending == null) rethrow;
      _logger.error(
        'Recepción $codigoRemision no enviada; encolando',
        error: e,
        stackTrace: st,
        tag: _tag,
      );
      await _enqueue(pending, codigoRemision, piezas, observacion);
    }
  }

  @override
  Future<void> guardarRecepcionLocal({
    required String codigoRemision,
    required List<RecepcionPieza> piezas,
  }) async {
    final local = _local;
    if (local == null) {
      throw const StorageException('Almacenamiento local no disponible');
    }
    await _saveLocal(local, codigoRemision, piezas, '');
    _logger.info(
      'Recepción $codigoRemision guardada solo en local '
      '(${piezas.length} piezas); se envía con la firma',
      tag: _tag,
    );
  }

  // Fix: la tabla local guarda OP + pieza en codigo_producto (clave de
  // RECIBIDO); se combina con lo ya guardado para que recibir una pieza desde
  // el escáner no borre las demás de la remisión.
  Future<void> _saveLocal(
    RecepcionLocalDatasource local,
    String codigoRemision,
    List<RecepcionPieza> piezas,
    String observacion,
  ) async {
    final previous = await local.leer(codigoRemision);
    final byKey = <String, EtiquetaRecepcion>{
      for (final e in previous?.etiquetas ?? const <EtiquetaRecepcion>[])
        e.codigoProducto.toUpperCase(): e,
      for (final p in piezas)
        p.receptionKey.toUpperCase(): EtiquetaRecepcion(
          codigoProducto: p.receptionKey,
          cantidadRecibida: p.receivedQuantity,
        ),
    };
    await local.guardar(
      RecepcionRegistrada(
        codigoRemision: codigoRemision,
        etiquetas: byKey.values.toList(),
        observacion: observacion.trim().isNotEmpty
            ? observacion
            : previous?.observacion ?? '',
      ),
    );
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
        // Fix: la clave incluye las piezas; recibir otra pieza escaneada
        // offline no reemplaza la anterior en la cola.
        id: 'recibe_obra_${code}_${piezas.map((p) => p.receptionKey).join(',')}',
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
                  'cantidad_esperada': p.expectedQuantity,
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
