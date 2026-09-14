import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/data/firma/datasources/firma_local_datasource.dart';
import 'package:skala/data/firma/datasources/firma_remote_datasource.dart';
import 'package:skala/data/firma/datasources/firma_sync_local_datasource.dart';
import 'package:skala/domain/entities/firma_digital.dart';
import 'package:skala/domain/entities/firma_registrada.dart';
import 'package:skala/domain/entities/tipo_firma_remision.dart';
import 'package:skala/domain/repositories/firma_repository.dart';

class FirmaRepositoryImpl implements FirmaRepository {
  FirmaRepositoryImpl(
    this._localDatasource,
    this._remoteDatasource, {
    FirmaSyncLocalDatasource? syncLocal,
    AppLogger? logger,
  }) : _syncLocal = syncLocal,
       _logger = logger ?? AppLogger.instance;

  final FirmaLocalDatasource _localDatasource;
  final FirmaRemoteDatasource _remoteDatasource;
  final FirmaSyncLocalDatasource? _syncLocal;
  final AppLogger _logger;

  @override
  Future<void> guardarFirma(FirmaDigital firma, TipoFirmaRemision tipo) =>
      _localDatasource.guardar(firma, tipo);

  @override
  Future<FirmaDigital?> obtenerFirma(TipoFirmaRemision tipo) =>
      _localDatasource.obtener(tipo);

  @override
  Future<void> enviarFirmaRemision({
    required String codigoRemision,
    required FirmaDigital firma,
    required TipoFirmaRemision tipo,
    String observacion = '',
  }) async {
    final syncLocal = _syncLocal;
    if (syncLocal != null) {
      await syncLocal.guardar(
        FirmaRegistrada(
          codigoRemision: codigoRemision,
          tipo: tipo,
          firmaB64: firma.firmaB64,
          fecha: firma.fecha,
        ),
      );
    }

    await _remoteDatasource.enviarFirma(
      codigoRemision: codigoRemision,
      firmaB64: firma.firmaB64,
      fecha: firma.fecha,
      tipo: tipo,
      observacion: observacion,
    );

    if (syncLocal != null) {
      try {
        await syncLocal.marcarSincronizado(codigoRemision, tipo);
      } on StorageException catch (e, st) {
        _logger.warning(
          'Firma enviada; no se pudo marcar sincronizado: $e',
          tag: 'Firma',
        );
        _logger.error(
          'Marcar sincronizado firma',
          error: e,
          stackTrace: st,
          tag: 'Firma',
        );
      }
    }
  }

  @override
  Future<void> marcarSincronizado(
    String codigoRemision,
    TipoFirmaRemision tipo,
  ) async => _syncLocal?.marcarSincronizado(codigoRemision, tipo);

  @override
  Future<List<FirmaRegistrada>> listarFirmasGuardadas() async =>
      _syncLocal?.listar() ?? const [];

  @override
  Future<void> eliminar(String codigoRemision, TipoFirmaRemision tipo) async =>
      _syncLocal?.eliminar(codigoRemision, tipo);
}
