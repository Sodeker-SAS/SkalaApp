import 'package:skala/domain/entities/estado_remision.dart';
import 'package:skala/domain/entities/remision.dart';

class RemisionPendienteReglas {
  const RemisionPendienteReglas._();

  static bool esPendienteRecibir(Remision remision) {
    final estado = EstadoRemision.fromCode(remision.estadoRemision);
    // Fix: incluye despachado (antes código 2 = enTransito); pendiente hasta recibidoobra.
    return estado == EstadoRemision.creado ||
        estado == EstadoRemision.despachado ||
        estado == EstadoRemision.enTransito;
  }

  static int contarPendientes(List<Remision> remisiones) =>
      remisiones.where(esPendienteRecibir).length;
}
