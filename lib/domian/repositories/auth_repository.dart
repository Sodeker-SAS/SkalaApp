import 'package:skala/domian/entities/credenciales.dart';
import 'package:skala/domian/entities/sesion.dart';

abstract class AuthRepository {
  Future<Sesion> iniciarSesion(Credenciales credenciales);
}
