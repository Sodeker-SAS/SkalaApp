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

// Fix: con red → API + cache por obra; sin red o sin sesión → cache.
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
  Future<List<SeguimientoObra>> fetchByProject(String projectCode) async {
    if (!await _network.isOnline) {
      return _fromCacheOrThrow(
        projectCode,
        const NetworkException('Sin conexión; usando datos locales'),
      );
    }
    if (!await _ensureSession.ensureVigenteIfNeeded()) {
      return _fromCacheOrThrow(
        projectCode,
        const AuthException('Sesión no vigente; usando datos locales'),
      );
    }

    try {
      final items = await _remote.fetchByProject(projectCode);
      try {
        await _local.replaceByProject(projectCode, items);
      } on StorageException catch (e) {
        _logger.warning(
          'Seguimientos remotos OK pero cache local falló: $e',
          tag: 'SeguimientoObraRepo',
        );
      }
      _offline.markOnline();
      return items;
    } on NetworkException catch (e) {
      return _fromCacheOrThrow(projectCode, e);
    } on AuthException catch (e) {
      return _fromCacheOrThrow(projectCode, e);
    }
  }

  @override
  Future<List<SeguimientoAdjunto>> fetchAttachments(int trackingCode) {
    // Fix: sin cache; las imágenes se ven por url y requieren red igualmente.
    return _remote.fetchAttachments(trackingCode);
  }

  Future<List<SeguimientoObra>> _fromCacheOrThrow(
    String projectCode,
    AppException cause,
  ) async {
    _logger.info(
      'Leyendo seguimientos de la obra $projectCode desde cache ($cause)',
      tag: 'SeguimientoObraRepo',
    );
    final cached = await _local.fetchByProject(projectCode);
    if (cached.isEmpty) {
      throw NetworkException(
        'Sin conexión y no hay seguimientos guardados de esta obra',
        cause: cause,
      );
    }
    _offline.markCached();
    return cached;
  }
}
