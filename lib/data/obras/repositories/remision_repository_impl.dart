import 'package:skala/data/obras/remision_mock_datasource.dart';
import 'package:skala/domian/entities/remision.dart';
import 'package:skala/domian/repositories/remision_repository.dart';

class RemisionRepositoryImpl implements RemisionRepository {
  RemisionRepositoryImpl(this._datasource);
  final RemisionMockDatasource _datasource;

  @override
  Future<List<Remision>> fetchRemisiones() => _datasource.fetchRemisiones();

  @override
  Future<Remision?> obtenerRemisionPorCodigo(String codigo) =>
      _datasource.fetchRemisionPorCodigo(codigo);
}
