import 'package:skala/domian/entities/estado_remision.dart';
import 'package:skala/domian/entities/remision.dart';

class RemisionPendienteReglas {
  const RemisionPendienteReglas._();

  static bool esPendienteRecibir(Remision remision) {
    final estado = EstadoRemision.fromCode(remision.estadoRemision);
    return estado == EstadoRemision.creado ||
        estado == EstadoRemision.enTransito;
  }

  static int contarPendientes(List<Remision> remisiones) =>
      remisiones.where(esPendienteRecibir).length;
}
