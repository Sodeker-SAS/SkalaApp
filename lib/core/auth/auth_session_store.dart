import 'package:skala/domian/entities/sesion.dart';

class AuthSessionStore {
  Sesion? _sesion;

  Sesion? get sesion => _sesion;

  bool get hasSesion {
    final actual = _sesion;
    return actual != null && actual.token.isNotEmpty;
  }

  bool get sesionVigente => _sesion?.estaVigente ?? false;

  String? get token {
    final actual = _sesion;
    if (actual == null || actual.token.isEmpty) return null;
    if (!actual.estaVigente) return null;
    return actual.token;
  }

  String? get tokenAlmacenado {
    final actual = _sesion;
    if (actual == null || actual.token.isEmpty) return null;
    return actual.token;
  }

  void setSesion(Sesion? sesion) {
    _sesion = sesion;
  }

  void clear() {
    _sesion = null;
  }
}
