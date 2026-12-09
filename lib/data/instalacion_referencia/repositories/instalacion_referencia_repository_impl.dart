import 'package:skala/core/auth/ensure_remote_session.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/core/network/network_status.dart';
import 'package:skala/core/network/offline_mode_store.dart';
import 'package:skala/data/instalacion_referencia/datasources/instalacion_referencia_local_datasource.dart';
import 'package:skala/data/instalacion_referencia/datasources/instalacion_referencia_remote_datasource.dart';
import 'package:skala/data/instalacion_referencia/mappers/architectural_reference_mapper.dart';
import 'package:skala/data/instalacion_referencia/mappers/installable_unit_mapper.dart';
import 'package:skala/domain/entities/architectural_reference.dart';
import 'package:skala/domain/entities/installable_unit.dart';
import 'package:skala/domain/entities/instalacion_lote.dart';
import 'package:skala/domain/repositories/instalacion_referencia_repository.dart';
import 'package:skala/domain/repositories/pending_sync_repository.dart';
import 'package:skala/domain/services/instalacion_lote_reglas.dart';

/// Con red: API y se guarda la caché. Sin red o si falla la red: la última
/// carga guardada. El envío masivo va directo o a la cola offline.
class InstalacionReferenciaRepositoryImpl
    implements InstalacionReferenciaRepository {
  InstalacionReferenciaRepositoryImpl(
    this._remote,
    this._local, {
    NetworkStatus? network,
    EnsureRemoteSession? ensureSession,
    OfflineModeStore? offline,
    PendingSyncRepository? pending,
    AppLogger? logger,
  }) : _network = network,
       _ensureSession = ensureSession,
       _offline = offline,
       _pending = pending,
       _logger = logger ?? AppLogger.instance;

  static const _tag = 'InstalacionReferencia';

  final InstalacionReferenciaRemoteDatasource _remote;
  final InstalacionReferenciaLocalDatasource _local;
  final NetworkStatus? _network;
  final EnsureRemoteSession? _ensureSession;
  final OfflineModeStore? _offline;
  final PendingSyncRepository? _pending;
  final AppLogger _logger;

  @override
  Future<List<ArchitecturalReference>> fetchReferences(String obraCode) async {
    final data = await _read(
      InstalacionReferenciaLocalDatasource.referencesKey(obraCode),
      () => _remote.fetchReferences(obraCode),
      'referencias de esta obra',
    );
    return ArchitecturalReferenceMapper.fromJsonList(data);
  }

  @override
  Future<List<InstallableUnit>> fetchUnits({
    required String obraCode,
    required int? contractItemId,
  }) async {
    final data = await _read(
      InstalacionReferenciaLocalDatasource.unitsKey(obraCode, contractItemId),
      () => _remote.fetchUnits(
        obraCode: obraCode,
        contractItemId: contractItemId,
      ),
      'unidades de esta referencia',
    );
    return InstallableUnitMapper.fromJsonList(data);
  }

  @override
  Future<ResultadoInstalacionLote> installBatch(InstalacionLote lote) async {
    final pieces = [
      for (final u in lote.units)
        {'orden_produccion': u.productionOrder, 'pieza': u.piece},
    ];
    final pending = _pending;
    final network = _network;

    if (pending != null && network != null && !await network.isOnline) {
      await _enqueue(pending, lote, pieces);
      await _applyLocally(lote);
      return ResultadoInstalacionLote.encolado;
    }

    try {
      await _remote.installBatch(pieces: pieces, steps: lote.steps);
    } on ValidationException {
      // El servidor rechazó el lote (p. ej. una unidad no está recibida):
      // reintentarlo no cambia nada, el instalador debe ver la causa.
      rethrow;
    } on AppException catch (e, st) {
      if (pending == null) rethrow;
      _logger.error(
        'Instalación masiva no enviada; encolando',
        error: e,
        stackTrace: st,
        tag: _tag,
      );
      await _enqueue(pending, lote, pieces);
      await _applyLocally(lote);
      return ResultadoInstalacionLote.encolado;
    }
    await _applyLocally(lote);
    _logger.info(
      'Instalación masiva enviada (${lote.units.length} unidades)',
      tag: _tag,
    );
    return ResultadoInstalacionLote.enviado;
  }

  @override
  Future<void> sendQueuedBatch({
    required List<({String productionOrder, int piece})> pieces,
    required List<String> steps,
  }) => _remote.installBatch(
    pieces: [
      for (final p in pieces)
        {'orden_produccion': p.productionOrder, 'pieza': p.piece},
    ],
    steps: steps,
  );

  Future<List<dynamic>> _read(
    String key,
    Future<List<dynamic>> Function() fetch,
    String what,
  ) async {
    final network = _network;
    final online = network == null || await network.isOnline;
    final session = _ensureSession;
    final vigente =
        online && (session == null || await session.ensureVigenteIfNeeded());

    if (vigente) {
      try {
        final data = await fetch();
        await _writeCache(key, data);
        _offline?.markOnline();
        return data;
      } on NetworkException catch (e) {
        return _fromCache(key, what, e);
      } on AuthException catch (e) {
        return _fromCache(key, what, e);
      }
    }
    return _fromCache(
      key,
      what,
      const NetworkException('Sin conexión; usando datos locales'),
    );
  }

  Future<List<dynamic>> _fromCache(
    String key,
    String what,
    AppException cause,
  ) async {
    final cached = await _local.read(key);
    if (cached == null) {
      throw NetworkException(
        'Sin conexión y no hay $what guardadas. '
        'Conéctate y ábrelas una vez para tenerlas sin red.',
        cause: cause,
      );
    }
    _offline?.markCached();
    return cached;
  }

  Future<void> _writeCache(String key, List<dynamic> data) async {
    try {
      await _local.write(key, data);
    } on StorageException catch (e, st) {
      _logger.error('Caché no guardada', error: e, stackTrace: st, tag: _tag);
    }
  }

  /// La caché de unidades refleja los pasos nuevos sin esperar al servidor,
  /// para que la lista no muestre como pendiente lo recién instalado.
  Future<void> _applyLocally(InstalacionLote lote) async {
    final porReferencia = <int?, Map<String, InstallableUnit>>{};
    for (final u in lote.units) {
      porReferencia.putIfAbsent(u.contractItemId, () => {})[u.installationKey] =
          u;
    }
    for (final entry in porReferencia.entries) {
      final key = InstalacionReferenciaLocalDatasource.unitsKey(
        lote.obraCode,
        entry.key,
      );
      try {
        final cached = await _local.read(key);
        if (cached == null) continue;
        final updated = [
          for (final u in InstallableUnitMapper.fromJsonList(cached))
            InstallableUnitMapper.toJson(
              entry.value.containsKey(u.installationKey)
                  ? InstalacionLoteReglas.aplicar(u, lote.steps)
                  : u,
            ),
        ];
        await _local.write(key, updated);
      } on StorageException catch (e, st) {
        _logger.error(
          'No se actualizó la caché tras instalar',
          error: e,
          stackTrace: st,
          tag: _tag,
        );
      }
    }
  }

  Future<void> _enqueue(
    PendingSyncRepository pending,
    InstalacionLote lote,
    List<Map<String, dynamic>> pieces,
  ) async {
    await pending.enqueue(
      PendingSyncEntry(
        id:
            'instalacion_lote_${lote.obraCode.trim()}_'
            '${DateTime.now().microsecondsSinceEpoch}',
        type: PendingSyncEntry.typeInstalacionLote,
        payload: {
          'obra': lote.obraCode.trim(),
          'piezas': pieces,
          'pasos': lote.steps,
        },
        createdAtIso: DateTime.now().toIso8601String(),
      ),
    );
    _logger.info(
      'Instalación masiva en cola (${pieces.length} unidades)',
      tag: _tag,
    );
  }
}
