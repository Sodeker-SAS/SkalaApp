import 'package:skala/core/auth/auth_session_store.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/core/network/network_status.dart';
import 'package:skala/core/network/offline_mode_store.dart';
import 'package:skala/data/obras/datasources/remision_detalle_local_datasource.dart';
import 'package:skala/data/obras/datasources/remision_detalle_remote_datasource.dart';
import 'package:skala/data/obras/mappers/remision_detalle_mapper.dart';

/// Fix: GENERAL/DETALLES/NC: un GET + persistencia SQLite para offline.
class RemisionDetalleFetchCache {
  RemisionDetalleFetchCache(
    this._remote,
    this._local,
    this._offline,
    this._sessionStore,
    this._network, {
    AppLogger? logger,
  }) : _logger = logger ?? AppLogger.instance;

  final RemisionDetalleRemoteDatasource _remote;
  final RemisionDetalleLocalDatasource _local;
  final OfflineModeStore _offline;
  final AuthSessionStore _sessionStore;
  final NetworkStatus _network;
  final AppLogger _logger;

  String? _consecutivo;
  RemisionDetalleMapped? _mapped;

  Future<RemisionDetalleMapped> get(String consecutivo) async {
    final codigo = consecutivo.trim();
    if (_mapped != null && _consecutivo == codigo) {
      return _mapped!;
    }

    // Fix: sin red / sin token vigente → SQLite sin HTTP.
    if (!await _network.isOnline || !_sessionStore.sesionVigente) {
      _logger.info(
        'Offline/sesión no vigente; detalle desde SQLite',
        tag: 'RemisionDetalleCache',
      );
      return _fromCacheOrThrow(
        codigo,
        const NetworkException('Sin conexión; usando datos locales'),
      );
    }

    try {
      final mapped = await _remote.fetchDetalle(consecutivo: codigo);
      try {
        await _local.replaceDetalle(codigo, mapped);
      } on StorageException catch (e, st) {
        _logger.warning(
          'Detalle remoto OK; cache local falló: $e',
          tag: 'RemisionDetalleCache',
        );
        _logger.error(
          'Cache detalle',
          error: e,
          stackTrace: st,
          tag: 'RemisionDetalleCache',
        );
      }
      _offline.markOnline();
      _mapped = mapped;
      _consecutivo = codigo;
      return mapped;
    } on NetworkException catch (e) {
      return _fromCacheOrThrow(codigo, e);
    } on AuthException catch (e) {
      return _fromCacheOrThrow(codigo, e);
    }
  }

  Future<RemisionDetalleMapped> _fromCacheOrThrow(
    String codigo,
    AppException cause,
  ) async {
    _logger.info(
      'Leyendo detalle de SQLite ($cause)',
      tag: 'RemisionDetalleCache',
    );
    final cached = await _local.fetchByConsecutivo(codigo);
    if (cached == null) {
      throw NetworkException(
        'Sin conexión y no hay detalle guardado para esta remisión. '
        'Conéctate y ábrela una vez para sincronizar.',
        cause: cause,
      );
    }
    _offline.markCached();
    _mapped = cached;
    _consecutivo = codigo;
    return cached;
  }

  RemisionDetalleMapped? get lastOrNull => _mapped;

  void clear() {
    _consecutivo = null;
    _mapped = null;
  }
}
