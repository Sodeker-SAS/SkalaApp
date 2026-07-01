import 'package:skala/data/instalacion/datasources/instalacion_local_datasource.dart';
import 'package:skala/domian/entities/instalacion.dart';
import 'package:skala/domian/repositories/instalacion_repository.dart';

class InstalacionRepositoryImpl implements InstalacionRepository {
  InstalacionRepositoryImpl(this._datasource);

  final InstalacionLocalDatasource _datasource;

  @override
  Future<void> guardarInstalacion(Instalacion instalacion) =>
      _datasource.guardar(instalacion);

  @override
  Future<Instalacion?> leerInstalacion(String obra) =>
      _datasource.leer(obra);
}
