import 'package:skala/core/auth/ensure_remote_session.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/core/network/network_status.dart';
import 'package:skala/core/network/offline_mode_store.dart';
import 'package:skala/data/obras/datasources/obras_local_datasource.dart';
import 'package:skala/data/obras/datasources/obras_remote_datasource.dart';
import 'package:skala/domain/entities/obra.dart';
import 'package:skala/domain/repositories/obra_repository.dart';

class ObrasRepositoryImpl implements ObraRepository {
  ObrasRepositoryImpl(
    this._remote,
    this._local,
    this._offline,
    this._network,
    this._ensureSession, {
    AppLogger? logger,
  }) : _logger = logger ?? AppLogger.instance;

  final ObrasRemoteDatasource _remote;
  final ObrasLocalDatasource _local;
  final OfflineModeStore _offline;
  final NetworkStatus _network;
  final EnsureRemoteSession _ensureSession;
  final AppLogger _logger;

  @override
  Future<List<Obra>> fetchObras() async {
    // Fix: solo sin red → local; con red renovar token y usar API.
    if (!await _network.isOnline) {
      _logger.info('Sin red; obras desde SQLite', tag: 'ObrasRepo');
      return _fromCacheOrThrow(
        const NetworkException('Sin conexión; usando datos locales'),
      );
    }

    if (!await _ensureSession.ensureVigenteIfNeeded()) {
      return _fromCacheOrThrow(
        const AuthException('Sesión no vigente; usando datos locales'),
      );
    }

    try {
      final obras = await _remote.fetchObras();
      // Fix: remoto vacío → local del día/caché (mismo criterio SicotApp).
      if (obras.isEmpty) {
        _logger.info('API obras vacío; intentando SQLite', tag: 'ObrasRepo');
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
    _logger.info('Leyendo obras de SQLite ($cause)', tag: 'ObrasRepo');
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

  @override
  Future<List<Obra>> findCachedByAddress({
    required String address,
    String city = '',
  }) => _local.findByAddress(address: address, city: city);

  @override
  Future<Obra?> findCachedByCode(String code) => _local.findByCode(code);
}
