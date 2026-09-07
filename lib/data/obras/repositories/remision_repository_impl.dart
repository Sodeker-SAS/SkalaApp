import 'package:skala/data/obras/datasources/remisiones_remote_datasource.dart';
import 'package:skala/data/obras/remision_mock_datasource.dart';
import 'package:skala/domian/entities/remision.dart';
import 'package:skala/domian/repositories/remision_repository.dart';

// Fix: listado desde API; búsqueda por código sigue en mock hasta endpoint dedicado.
class RemisionRepositoryImpl implements RemisionRepository {
  RemisionRepositoryImpl(this._remote, this._mockForCodigo);

  final RemisionesRemoteDatasource _remote;
  final RemisionMockDatasource _mockForCodigo;

  @override
  Future<List<Remision>> fetchRemisiones({required String consecutivoObra}) =>
      _remote.fetchRemisiones(consecutivoObra: consecutivoObra);

  @override
  Future<Remision?> obtenerRemisionPorCodigo(String codigo) =>
      _mockForCodigo.fetchRemisionPorCodigo(codigo);
}
