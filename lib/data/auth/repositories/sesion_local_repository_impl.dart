import 'package:skala/data/auth/datasources/sesion_local_datasource.dart';
import 'package:skala/domian/entities/sesion.dart';
import 'package:skala/domian/repositories/sesion_local_repository.dart';

class SesionLocalRepositoryImpl implements SesionLocalRepository {
  SesionLocalRepositoryImpl(this._datasource);

  final SesionLocalDatasource _datasource;

  @override
  Future<void> guardarSesion(Sesion sesion) => _datasource.guardar(sesion);

  @override
  Future<Sesion?> leerSesion() => _datasource.leer();

  @override
  Future<void> limpiarSesion() => _datasource.limpiar();
}
