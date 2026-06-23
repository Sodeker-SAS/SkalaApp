import 'package:skala/domian/entities/sesion.dart';

// Fix: contrato de persistencia local; login remoto sigue en AuthRepository.
abstract class SesionLocalRepository {
  Future<void> guardarSesion(Sesion sesion);

  Future<Sesion?> leerSesion();

  Future<void> limpiarSesion();
}
