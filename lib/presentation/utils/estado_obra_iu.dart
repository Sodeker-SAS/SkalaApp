import 'package:skala/domian/entities/estado_obra.dart';

// Fix: labels de chips de filtro; TODAS no es un estado persistido de obra.
String estadoObraLabel(EstadoObra estado) => switch (estado) {
  EstadoObra.todos => 'TODAS',
  EstadoObra.enProceso => 'EN PROCESO',
  EstadoObra.finalizado => 'FINALIZADO',
};
