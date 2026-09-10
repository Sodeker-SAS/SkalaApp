import 'package:skala/core/auth/ensure_remote_session.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/core/network/network_status.dart';
import 'package:skala/core/network/offline_mode_store.dart';
import 'package:skala/data/auth/etiqueta/datasources/etiqueta_local_datasource.dart';
import 'package:skala/data/auth/etiqueta/datasources/etiqueta_remote_datasource.dart';
import 'package:skala/domian/entities/etiqueta.dart';
import 'package:skala/domian/repositories/etiqueta_repository.dart';

/// Fix: con red renueva token si hace falta; luego GET etiqueta. Con
/// local/network configurados, cachea en SQLite y cae a ese cache sin red
/// (antes el GET de escaneo no tenía ningún fallback offline).
class EtiquetaRepositoryImpl implements EtiquetaRepository {
  EtiquetaRepositoryImpl(
    this._remote,
    this._ensureSession, {
    EtiquetaLocalDatasource? local,
    OfflineModeStore? offline,
    NetworkStatus? network,
    AppLogger? logger,
  }) : _local = local,
       _offline = offline,
       _network = network,
       _logger = logger ?? AppLogger.instance;

  final EtiquetaRemoteDatasource _remote;
  final EnsureRemoteSession _ensureSession;
  final EtiquetaLocalDatasource? _local;
  final OfflineModeStore? _offline;
  final NetworkStatus? _network;
  final AppLogger _logger;

  @override
  Future<Etiqueta> obtenerPorCodigo(String codigo) async {
    final local = _local;
    final network = _network;
    // Fix: llamadores que no pasan cache (p.ej. flush de %) mantienen el
    // comportamiento directo de siempre, sin fallback local.
    if (local == null || network == null) {
      return _fetchRemoto(codigo);
    }

    if (!await network.isOnline) {
      _logger.info('Sin red; etiqueta desde SQLite', tag: 'EtiquetaRepo');
      return _fromCacheOrThrow(
        local,
        codigo,
        const NetworkException('Sin conexión; usando datos locales'),
      );
    }

    try {
      final etiqueta = await _fetchRemoto(codigo);
      try {
        await local.guardar(etiqueta);
      } on StorageException catch (e, st) {
        _logger.warning(
          'Etiqueta remota OK; cache local falló: $e',
          tag: 'EtiquetaRepo',
        );
        _logger.error(
          'Cache etiqueta',
          error: e,
          stackTrace: st,
          tag: 'EtiquetaRepo',
        );
      }
      _offline?.markOnline();
      return etiqueta;
    } on NetworkException catch (e) {
      return _fromCacheOrThrow(local, codigo, e);
    } on AuthException catch (e) {
      return _fromCacheOrThrow(local, codigo, e);
    }
  }

  Future<Etiqueta> _fetchRemoto(String codigo) async {
    if (!await _ensureSession.ensureVigenteIfNeeded()) {
      throw const AuthException(
        'Sesión no vigente. Conéctate para consultar la etiqueta.',
      );
    }
    return _remote.fetchByCode(codigo);
  }

  Future<Etiqueta> _fromCacheOrThrow(
    EtiquetaLocalDatasource local,
    String codigo,
    AppException cause,
  ) async {
    _logger.info('Leyendo etiqueta de SQLite ($cause)', tag: 'EtiquetaRepo');
    final cached = await local.fetchByCode(codigo);
    if (cached == null) {
      throw NetworkException(
        'Sin conexión y no hay datos guardados para esta etiqueta. '
        'Conéctate a internet y escanéala una vez para sincronizar.',
        cause: cause,
      );
    }
    _offline?.markCached();
    return cached;
  }

  @override
  Future<void> actualizarPorcentajeInstalacion({
    required String codigo,
    required double porcentaje,
  }) async {
    // Fix: misma renovación de token que el GET antes del POST de % instalación.
    if (!await _ensureSession.ensureVigenteIfNeeded()) {
      throw const AuthException(
        'Sesión no vigente. Conéctate para enviar el porcentaje.',
      );
    }
    return _remote.actualizarPorcentajeInstalacion(
      codigo: codigo,
      porcentaje: porcentaje,
    );
  }
}
