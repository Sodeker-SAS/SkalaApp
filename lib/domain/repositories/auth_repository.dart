import 'package:skala/domain/entities/credenciales.dart';
import 'package:skala/domain/entities/sesion.dart';

abstract class AuthRepository {
  Future<Sesion> iniciarSesion(Credenciales credenciales);

  /// Fix: restaura sesión local; si el token caducó, renueva en silencio.
  Future<Sesion?> restaurarSesion();

  Future<void> cerrarSesion();
}
