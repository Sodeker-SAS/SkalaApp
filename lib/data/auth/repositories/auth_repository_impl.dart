import 'package:skala/data/auth/datasources/auth_mock_datasource.dart';
import 'package:skala/domian/entities/credenciales.dart';
import 'package:skala/domian/entities/sesion.dart';
import 'package:skala/domian/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._datasource);
  final AuthMockDatasource _datasource;

  @override
  Future<Sesion> iniciarSesion(Credenciales credenciales) =>
      _datasource.iniciarSesion(credenciales);
}
