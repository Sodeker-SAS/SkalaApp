import 'package:skala/data/firma/datasources/firma_local_datasource.dart';
import 'package:skala/domian/entities/firma_digital.dart';
import 'package:skala/domian/repositories/firma_repository.dart';

class FirmaRepositoryImpl implements FirmaRepository {
  FirmaRepositoryImpl(this._datasource);

  final FirmaLocalDatasource _datasource;

  @override
  Future<void> guardarFirma(FirmaDigital firma) => _datasource.guardar(firma);
}
