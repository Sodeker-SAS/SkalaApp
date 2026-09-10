import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/core/network/network_status.dart';
import 'package:skala/data/obras/datasources/recepcion_remote_datasource.dart';
import 'package:skala/domian/entities/etiqueta_recepcion.dart';
import 'package:skala/domian/repositories/pending_sync_repository.dart';
import 'package:skala/domian/repositories/recepcion_remision_repository.dart';

class RecepcionRemisionRepositoryImpl implements RecepcionRemisionRepository {
  RecepcionRemisionRepositoryImpl(
    this._remoteDatasource, {
    NetworkStatus? network,
    PendingSyncRepository? pending,
    AppLogger? logger,
  })  : _network = network,
        _pending = pending,
        _logger = logger ?? AppLogger.instance;

  final RecepcionRemoteDatasource _remoteDatasource;
  final NetworkStatus? _network;
  final PendingSyncRepository? _pending;
  final AppLogger _logger;

  @override
  Future<void> enviarRecepcion({
    required String codigoRemision,
    required List<EtiquetaRecepcion> etiquetas,
  }) async {
    final network = _network;
    final pending = _pending;
    // Fix: sin red → cola local; flush al recuperar (repo flush sin network/pending).
    if (network != null && pending != null && !await network.isOnline) {
      await _enqueueLocal(
        pending: pending,
        codigoRemision: codigoRemision,
        etiquetas: etiquetas,
      );
      return;
    }

    try {
      await _remoteDatasource.enviarRecepcion(
        codigoRemision: codigoRemision,
        etiquetas: etiquetas,
      );
    } on NetworkException catch (e) {
      if (pending == null) rethrow;
      // Fix: red “hay Wi‑Fi” pero API falla → igualmente deja en local.
      _logger.warning(
        'Recepción falló por red; encolando local: $e',
        tag: 'Recepcion',
      );
      await _enqueueLocal(
        pending: pending,
        codigoRemision: codigoRemision,
        etiquetas: etiquetas,
      );
    }
  }

  Future<void> _enqueueLocal({
    required PendingSyncRepository pending,
    required String codigoRemision,
    required List<EtiquetaRecepcion> etiquetas,
  }) async {
    final codigo = codigoRemision.trim();
    await pending.enqueue(
      PendingSyncEntry(
        id: 'recepcion_$codigo',
        type: PendingSyncEntry.typeRecepcion,
        payload: {
          'codigoRemision': codigo,
          'etiquetas': etiquetas
              .map(
                (e) => {
                  'codigo_producto': e.codigoProducto,
                  'cantidad_recibida': e.cantidadRecibida,
                },
              )
              .toList(),
        },
        createdAtIso: DateTime.now().toIso8601String(),
      ),
    );
    _logger.info(
      'Recepción $codigo guardada en cola local',
      tag: 'Recepcion',
    );
  }
}
