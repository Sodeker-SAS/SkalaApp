import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/core/network/network_status.dart';
import 'package:skala/data/obras/datasources/recepcion_local_datasource.dart';
import 'package:skala/data/obras/datasources/recepcion_remote_datasource.dart';
import 'package:skala/domain/entities/etiqueta_recepcion.dart';
import 'package:skala/domain/entities/recepcion_registrada.dart';
import 'package:skala/domain/repositories/pending_sync_repository.dart';
import 'package:skala/domain/repositories/recepcion_remision_repository.dart';

class RecepcionRemisionRepositoryImpl implements RecepcionRemisionRepository {
  RecepcionRemisionRepositoryImpl(
    this._remoteDatasource, {
    RecepcionLocalDatasource? local,
    NetworkStatus? network,
    PendingSyncRepository? pending,
    AppLogger? logger,
  }) : _local = local,
       _network = network,
       _pending = pending,
       _logger = logger ?? AppLogger.instance;

  final RecepcionRemoteDatasource _remoteDatasource;
  final RecepcionLocalDatasource? _local;
  final NetworkStatus? _network;
  final PendingSyncRepository? _pending;
  final AppLogger _logger;

  @override
  Future<void> enviarRecepcion({
    required String codigoRemision,
    required List<EtiquetaRecepcion> etiquetas,
    String observacion = '',
  }) async {
    // Fix: guarda local primero (igual que instalación); no depende de la red.
    final local = _local;
    if (local != null) {
      await local.guardar(
        RecepcionRegistrada(
          codigoRemision: codigoRemision,
          etiquetas: etiquetas,
          observacion: observacion,
        ),
      );
    }

    final network = _network;
    final pending = _pending;
    // Fix: sin red → cola local; flush al recuperar (repo flush sin network/pending).
    if (network != null && pending != null && !await network.isOnline) {
      await _enqueueLocal(
        pending: pending,
        codigoRemision: codigoRemision,
        etiquetas: etiquetas,
        observacion: observacion,
      );
      return;
    }

    try {
      // Fix: observación ya no viaja aquí; va con firma_transportador (POST /firmas).
      await _remoteDatasource.enviarRecepcion(
        codigoRemision: codigoRemision,
        etiquetas: etiquetas,
      );
      // Fix: marca sincronizado (soporte purga 7 días).
      if (local != null) {
        try {
          await local.marcarSincronizado(codigoRemision);
        } on StorageException catch (e, st) {
          _logger.warning(
            'Recepción enviada; no se pudo marcar sincronizado: $e',
            tag: 'Recepcion',
          );
          _logger.error(
            'Marcar sincronizado recepción',
            error: e,
            stackTrace: st,
            tag: 'Recepcion',
          );
        }
      }
      _logger.info(
        'Recepción $codigoRemision enviada al API '
        '(${etiquetas.length} etiquetas'
        '${observacion.trim().isEmpty ? '' : ', con observación'})',
        tag: 'Recepcion',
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
        observacion: observacion,
      );
    }
  }

  Future<void> _enqueueLocal({
    required PendingSyncRepository pending,
    required String codigoRemision,
    required List<EtiquetaRecepcion> etiquetas,
    required String observacion,
  }) async {
    final codigo = codigoRemision.trim();
    await pending.enqueue(
      PendingSyncEntry(
        id: 'recepcion_$codigo',
        type: PendingSyncEntry.typeRecepcion,
        payload: {
          'codigoRemision': codigo,
          // Fix: no perder observación al reintentar offline.
          if (observacion.trim().isNotEmpty) 'observacion': observacion.trim(),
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
    _logger.info('Recepción $codigo guardada en cola local', tag: 'Recepcion');
  }

  @override
  Future<void> marcarSincronizado(String codigoRemision) async =>
      _local?.marcarSincronizado(codigoRemision);

  @override
  Future<List<String>> listarRemisionesGuardadas() async =>
      _local?.listarRemisionesGuardadas() ?? const [];

  @override
  Future<RecepcionRegistrada?> leerRegistrada(String codigoRemision) async =>
      _local?.leer(codigoRemision);

  @override
  Future<void> eliminar(String codigoRemision) async =>
      _local?.eliminar(codigoRemision);
}
