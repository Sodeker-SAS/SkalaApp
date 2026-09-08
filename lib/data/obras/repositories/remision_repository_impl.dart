import 'package:skala/core/auth/ensure_remote_session.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/core/network/network_status.dart';
import 'package:skala/core/network/offline_mode_store.dart';
import 'package:skala/data/obras/datasources/remisiones_local_datasource.dart';
import 'package:skala/data/obras/datasources/remisiones_remote_datasource.dart';
import 'package:skala/data/obras/remision_mock_datasource.dart';
import 'package:skala/domian/entities/remision.dart';
import 'package:skala/domian/repositories/remision_repository.dart';

// Fix: listado API + cache SQLite; búsqueda por código sigue en mock.
class RemisionRepositoryImpl implements RemisionRepository {
  RemisionRepositoryImpl(
    this._remote,
    this._local,
    this._mockForCodigo,
    this._offline,
    this._network,
    this._ensureSession, {
    AppLogger? logger,
  }) : _logger = logger ?? AppLogger.instance;

  final RemisionesRemoteDatasource _remote;
  final RemisionesLocalDatasource _local;
  final RemisionMockDatasource _mockForCodigo;
  final OfflineModeStore _offline;
  final NetworkStatus _network;
  final EnsureRemoteSession _ensureSession;
  final AppLogger _logger;

  @override
  Future<List<Remision>> fetchRemisiones({
    required String consecutivoObra,
  }) async {
    // Fix: solo sin red → local; con red renovar token y usar API.
    if (!await _network.isOnline) {
      _logger.info(
        'Sin red; remisiones desde SQLite',
        tag: 'RemisionesRepo',
      );
      return _fromCacheOrThrow(
        consecutivoObra,
        const NetworkException('Sin conexión; usando datos locales'),
      );
    }

    if (!await _ensureSession.ensureVigenteIfNeeded()) {
      return _fromCacheOrThrow(
        consecutivoObra,
        const AuthException('Sesión no vigente; usando datos locales'),
      );
    }

    try {
      final remisiones = await _remote.fetchRemisiones(
        consecutivoObra: consecutivoObra,
      );
      if (remisiones.isEmpty) {
        final cached = await _local.fetchByObra(consecutivoObra);
        if (cached.isNotEmpty) {
          _offline.markCached();
          return cached;
        }
      }
      try {
        await _local.replaceForObra(consecutivoObra, remisiones);
      } on StorageException catch (e, st) {
        _logger.warning(
          'Remisiones remotas OK pero cache local falló: $e',
          tag: 'RemisionesRepo',
        );
        _logger.error(
          'Cache remisiones',
          error: e,
          stackTrace: st,
          tag: 'RemisionesRepo',
        );
      }
      _offline.markOnline();
      return remisiones;
    } on NetworkException catch (e) {
      return _fromCacheOrThrow(consecutivoObra, e);
    } on AuthException catch (e) {
      return _fromCacheOrThrow(consecutivoObra, e);
    }
  }

  Future<List<Remision>> _fromCacheOrThrow(
    String consecutivoObra,
    AppException cause,
  ) async {
    _logger.info(
      'Leyendo remisiones de SQLite ($cause)',
      tag: 'RemisionesRepo',
    );
    final cached = await _local.fetchByObra(consecutivoObra);
    if (cached.isEmpty) {
      throw NetworkException(
        'Sin conexión y no hay remisiones guardadas para esta obra. '
        'Conéctate y abre el listado una vez para sincronizar.',
        cause: cause,
      );
    }
    _offline.markCached();
    return cached;
  }

  @override
  Future<Remision?> obtenerRemisionPorCodigo(String codigo) =>
      _mockForCodigo.fetchRemisionPorCodigo(codigo);
}
