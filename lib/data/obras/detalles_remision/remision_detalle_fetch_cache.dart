import 'package:skala/core/auth/ensure_remote_session.dart';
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
    this._network,
    this._ensureSession, {
    AppLogger? logger,
  }) : _logger = logger ?? AppLogger.instance;

  final RemisionDetalleRemoteDatasource _remote;
  final RemisionDetalleLocalDatasource _local;
  final OfflineModeStore _offline;
  final NetworkStatus _network;
  final EnsureRemoteSession _ensureSession;
  final AppLogger _logger;

  String? _consecutivo;
  RemisionDetalleMapped? _mapped;

  Future<RemisionDetalleMapped> get(String consecutivo) async {
    final codigo = consecutivo.trim();

    // Fix: solo sin red → local; con red renovar token y usar API.
    if (!await _network.isOnline) {
      if (_mapped != null && _consecutivo == codigo) {
        return _mapped!;
      }
      _logger.info(
        'Sin red; detalle desde SQLite',
        tag: 'RemisionDetalleCache',
      );
      return _fromCacheOrThrow(
        codigo,
        const NetworkException('Sin conexión; usando datos locales'),
      );
    }

    if (!await _ensureSession.ensureVigenteIfNeeded()) {
      if (_mapped != null && _consecutivo == codigo) {
        return _mapped!;
      }
      return _fromCacheOrThrow(
        codigo,
        const AuthException('Sesión no vigente; usando datos locales'),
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
        'No hay detalle guardado para esta remisión. '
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

  /// Fix: consulta SQLite sin HTTP — precarga no debe golpear API si ya hay cache.
  Future<bool> hasLocal(String consecutivo) async {
    final codigo = consecutivo.trim();
    if (codigo.isEmpty) return false;
    final cached = await _local.fetchByConsecutivo(codigo);
    return cached != null;
  }

  // Fix: al volver de Instalar hay que forzar GET; clear total afectaría otras pantallas.
  void invalidate(String consecutivo) {
    final codigo = consecutivo.trim();
    if (codigo.isEmpty) return;
    if (_consecutivo == codigo) {
      _consecutivo = null;
      _mapped = null;
    }
  }

  void clear() {
    _consecutivo = null;
    _mapped = null;
  }
}
