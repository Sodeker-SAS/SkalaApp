import 'package:skala/domain/entities/credenciales.dart';
import 'package:skala/domain/entities/sesion.dart';

// Fix: contrato de persistencia local; login remoto sigue en AuthRepository.
abstract class SesionLocalRepository {
  Future<void> guardarSesion(Sesion sesion);

  Future<Sesion?> leerSesion();

  Future<void> guardarCredenciales(Credenciales credenciales);

  Future<Credenciales?> leerCredenciales();

  Future<void> limpiarSesion();
}
