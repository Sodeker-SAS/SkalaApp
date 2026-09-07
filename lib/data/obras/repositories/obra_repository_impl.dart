import 'package:skala/data/obras/datasources/obras_remote_datasource.dart';
import 'package:skala/domian/entities/obra.dart';
import 'package:skala/domian/repositories/obra_repository.dart';

class ObrasRepositoryImpl implements ObraRepository {
  ObrasRepositoryImpl(this._datasource);
  final ObrasRemoteDatasource _datasource;

  @override
  Future<List<Obra>> fetchObras() => _datasource.fetchObras();
}
