import 'package:skala/data/obras/listados_estructuras_mock_datasource.dart';
import 'package:skala/domain/entities/listado_estructuras.dart';
import 'package:skala/domain/repositories/listado_estructura_repository.dart';

class ListadosEstructuraRepositoryImpl implements ListadoEstructuraRepository {
  ListadosEstructuraRepositoryImpl(this._datasource);
  final ListadosEstructurasMockDatasource _datasource;

  @override
  Future<List<ListadoEstructuras>> fetchListadoEstructuras() =>
      _datasource.fetchListadoEstructuras();
}
