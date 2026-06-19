import 'package:skala/domian/entities/estado_remision.dart';

// Fix: textos de pantalla fuera del dominio; antes vivían en EstadoRemision.labelUi.
String estadoRemisionLabel(EstadoRemision estado) => switch (estado) {
  EstadoRemision.creado => 'Creado',
  EstadoRemision.enTransito => 'En transito',
  EstadoRemision.finalizado => 'Finalizado',
  EstadoRemision.anulado => 'Anulado',
};
