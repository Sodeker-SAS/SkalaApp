import 'package:skala/domain/entities/estado_remision.dart';

// Fix: labels alineados al enum ampliado (borrador/despachado/recibidoobra); finalizado ya no existe.
String estadoRemisionLabel(EstadoRemision estado) => switch (estado) {
  EstadoRemision.todos => 'TODOS',
  EstadoRemision.borrador => 'BORRADOR',
  EstadoRemision.creado => 'CREADO',
  EstadoRemision.despachado => 'DESPACHADO',
  EstadoRemision.enTransito => 'EN TRANSITO',
  EstadoRemision.recibidoobra => 'RECIBIDO OBRA',
  EstadoRemision.anulado => 'ANULADO',
};
