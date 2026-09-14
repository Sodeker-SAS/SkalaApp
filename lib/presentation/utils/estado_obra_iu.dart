import 'package:skala/domain/entities/estado_obra.dart';

// Fix: labels de chips de filtro; TODAS no es un estado persistido de obra.
String estadoObraLabel(EstadoObra estado) => switch (estado) {
  EstadoObra.todos => 'TODAS',
  EstadoObra.creado => 'CREADO',
  EstadoObra.radicado => 'RADICADO',
  EstadoObra.finalizado => 'FINALIZADO',
  EstadoObra.anulado => 'ANULADO',
};
