import 'package:skala/core/auth/ensure_remote_session.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/core/network/network_status.dart';
import 'package:skala/core/network/offline_mode_store.dart';
import 'package:skala/data/seguimiento/datasources/seguimiento_obra_local_datasource.dart';
import 'package:skala/data/seguimiento/datasources/seguimiento_obra_remote_datasource.dart';
import 'package:skala/domain/entities/seguimiento/seguimiento_adjunto.dart';
import 'package:skala/domain/entities/seguimiento/seguimiento_obra.dart';
import 'package:skala/domain/repositories/seguimiento_obra_repository.dart';

class SeguimientoObraRepositoryImpl implements SeguimientoObraRepository {
  SeguimientoObraRepositoryImpl(
    this._remote,
    this._local,
    this._offline,
    this._network,
    this._ensureSession, {
    AppLogger? logger,
  }) : _logger = logger ?? AppLogger.instance;

  final SeguimientoObraRemoteDatasource _remote;
  final SeguimientoObraLocalDatasource _local;
  final OfflineModeStore _offline;
  final NetworkStatus _network;
  final EnsureRemoteSession _ensureSession;
  final AppLogger _logger;

  @override
  Future<List<SeguimientoObra>> fetchByProject(String projectCode) {
    return _fetchWithCache(
      label: 'la obra $projectCode',
      fetchRemote: () => _remote.fetchByProject(projectCode),
      readCache: () => _local.fetchByProject(projectCode),
      writeCache: (items) => _local.replaceByProject(projectCode, items),
    );
  }

  // Fix: tab Seguimiento del detalle de remisión.
  @override
  Future<List<SeguimientoObra>> fetchByRemision(String remisionCode) {
    return _fetchWithCache(
      label: 'la remisión $remisionCode',
      fetchRemote: () => _remote.fetchByRemision(remisionCode),
      readCache: () => _local.fetchByRemision(remisionCode),
      writeCache: (items) => _local.replaceByRemision(remisionCode, items),
    );
  }

  @override
  Future<List<SeguimientoAdjunto>> fetchAttachments(int trackingCode) {
    // Fix: sin cache; las imágenes se ven por url y requieren red igualmente.
    return _remote.fetchAttachments(trackingCode);
  }

  // Fix: misma estrategia red/cache para obra y remisión; solo cambia el origen.
  Future<List<SeguimientoObra>> _fetchWithCache({
    required String label,
    required Future<List<SeguimientoObra>> Function() fetchRemote,
    required Future<List<SeguimientoObra>> Function() readCache,
    required Future<void> Function(List<SeguimientoObra> items) writeCache,
  }) async {
    if (!await _network.isOnline) {
      return _fromCacheOrThrow(
        label,
        readCache,
        const NetworkException('Sin conexión; usando datos locales'),
      );
    }
    if (!await _ensureSession.ensureVigenteIfNeeded()) {
      return _fromCacheOrThrow(
        label,
        readCache,
        const AuthException('Sesión no vigente; usando datos locales'),
      );
    }

    try {
      final items = await fetchRemote();
      try {
        await writeCache(items);
      } on StorageException catch (e) {
        _logger.warning(
          'Seguimientos remotos de $label OK pero cache local falló: $e',
          tag: 'SeguimientoObraRepo',
        );
      }
      _offline.markOnline();
      return items;
    } on NetworkException catch (e) {
      return _fromCacheOrThrow(label, readCache, e);
    } on AuthException catch (e) {
      return _fromCacheOrThrow(label, readCache, e);
    }
  }

  Future<List<SeguimientoObra>> _fromCacheOrThrow(
    String label,
    Future<List<SeguimientoObra>> Function() readCache,
    AppException cause,
  ) async {
    _logger.info(
      'Leyendo seguimientos de $label desde cache ($cause)',
      tag: 'SeguimientoObraRepo',
    );
    final cached = await readCache();
    if (cached.isEmpty) {
      throw NetworkException(
        'Sin conexión y no hay seguimientos guardados de $label',
        cause: cause,
      );
    }
    _offline.markCached();
    return cached;
  }
}
