import 'package:skala/domain/entities/credenciales.dart';
import 'package:skala/domain/entities/sesion.dart';

abstract class AuthRepository {
  Future<Sesion> iniciarSesion(Credenciales credenciales);

  /// Fix: restaura sesión local; si el token caducó, renueva en silencio.
  Future<Sesion?> restaurarSesion();

  /// Fix: fuerza re-login con credenciales guardadas sin mirar vigencia local
  /// (cubre el caso donde el backend invalidó la sesión, p.ej. se limpió la
  /// DB, pese a que el token todavía no expiró según el reloj del teléfono).
  Future<Sesion?> reautenticar();

  Future<void> cerrarSesion();
}
