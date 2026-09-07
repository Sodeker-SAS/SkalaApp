import 'package:skala/core/auth/auth_session_store.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/core/network/network_status.dart';
import 'package:skala/core/network/offline_mode_store.dart';
import 'package:skala/data/obras/datasources/obras_local_datasource.dart';
import 'package:skala/data/obras/datasources/obras_remote_datasource.dart';
import 'package:skala/domian/entities/obra.dart';
import 'package:skala/domian/repositories/obra_repository.dart';

class ObrasRepositoryImpl implements ObraRepository {
  ObrasRepositoryImpl(
    this._remote,
    this._local,
    this._offline,
    this._sessionStore,
    this._network, {
    AppLogger? logger,
  }) : _logger = logger ?? AppLogger.instance;

  final ObrasRemoteDatasource _remote;
  final ObrasLocalDatasource _local;
  final OfflineModeStore _offline;
  final AuthSessionStore _sessionStore;
  final NetworkStatus _network;
  final AppLogger _logger;

  @override
  Future<List<Obra>> fetchObras() async {
    // Fix: lectura offline estilo SicotApp — sin red o sin token vigente → SQLite.
    if (!await _network.isOnline || !_sessionStore.sesionVigente) {
      _logger.info(
        'Offline/sesión no vigente; obras desde SQLite',
        tag: 'ObrasRepo',
      );
      return _fromCacheOrThrow(
        const NetworkException('Sin conexión; usando datos locales'),
      );
    }

    try {
      final obras = await _remote.fetchObras();
      // Fix: remoto vacío → local del día/caché (mismo criterio SicotApp).
      if (obras.isEmpty) {
        _logger.info(
          'API obras vacío; intentando SQLite',
          tag: 'ObrasRepo',
        );
        final cached = await _local.fetchAll();
        if (cached.isNotEmpty) {
          _offline.markCached();
          return cached;
        }
      }
      try {
        await _local.replaceAll(obras);
      } on StorageException catch (e, st) {
        _logger.warning(
          'Obras remotas OK pero cache local falló: $e',
          tag: 'ObrasRepo',
        );
        _logger.error(
          'Cache obras',
          error: e,
          stackTrace: st,
          tag: 'ObrasRepo',
        );
      }
      _offline.markOnline();
      return obras;
    } on NetworkException catch (e) {
      return _fromCacheOrThrow(e);
    } on AuthException catch (e) {
      return _fromCacheOrThrow(e);
    }
  }

  Future<List<Obra>> _fromCacheOrThrow(AppException cause) async {
    _logger.info(
      'Leyendo obras de SQLite ($cause)',
      tag: 'ObrasRepo',
    );
    final cached = await _local.fetchAll();
    if (cached.isEmpty) {
      throw NetworkException(
        'Sin conexión y no hay obras guardadas en el dispositivo. '
        'Conéctate a internet y abre Obras una vez para sincronizar.',
        cause: cause,
      );
    }
    _offline.markCached();
    return cached;
  }
}
