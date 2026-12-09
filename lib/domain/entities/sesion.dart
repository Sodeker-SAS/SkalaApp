import 'package:skala/domain/entities/user_role.dart';

class Sesion {
  const Sesion({
    required this.usuario,
    required this.token,
    required this.nombre,
    required this.rol,
    required this.identificacion,
    this.expiraEn,
    this.vigenciaMinutos,
  });

  /// Usuario con el que inició sesión (formulario / email).
  final String usuario;
  final String token;
  final String nombre;
  final String rol;
  final String identificacion;
  final DateTime? expiraEn;
  final int? vigenciaMinutos;
  UserRole get userRole => UserRole.fromRaw(rol);

  /// Puede marcar RECIBIDO en el detalle de una remisión.
  bool get recibeEnObra => UserRole.recibeEnObra(rol);

  // Fix: margen 30s para renovar antes de que el Bearer falle en el API.
  bool get estaVigente {
    if (token.isEmpty) return false;
    final expira = expiraEn;
    if (expira == null) return true;
    return DateTime.now().isBefore(
      expira.subtract(const Duration(seconds: 30)),
    );
  }
}
