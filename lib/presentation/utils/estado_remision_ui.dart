import 'package:skala/domian/entities/estado_remision.dart';

// Fix: textos de pantalla fuera del dominio; etiquetas en mayúsculas como el resto del listado.
String estadoRemisionLabel(EstadoRemision estado) => switch (estado) {
  EstadoRemision.todos => 'TODOS',
  EstadoRemision.creado => 'CREADO',
  EstadoRemision.enTransito => 'EN TRANSITO',
  EstadoRemision.finalizado => 'FINALIZADO',
  EstadoRemision.anulado => 'ANULADO',
};
