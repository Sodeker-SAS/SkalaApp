import 'package:skala/data/firma/datasources/firma_local_datasource.dart';
import 'package:skala/domian/entities/firma_digital.dart';
import 'package:skala/domian/entities/tipo_firma_remision.dart';
import 'package:skala/domian/repositories/firma_repository.dart';

class FirmaRepositoryImpl implements FirmaRepository {
  FirmaRepositoryImpl(this._localDatasource);

  final FirmaLocalDatasource _localDatasource;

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
  }) {
    // Paso 4: delegar a FirmaApiDatasource cuando exista el endpoint.
    throw UnimplementedError('Envío de firma al backend pendiente de API');
  }
}
