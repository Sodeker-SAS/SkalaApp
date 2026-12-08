import 'package:skala/domain/entities/estado_obra.dart';

// Labels de chips de filtro y de la tarjeta de obra; TODAS no es un estado
// persistido de obra. RADICADO se muestra como EN EJECUCIÓN.
String estadoObraLabel(EstadoObra estado) => switch (estado) {
  EstadoObra.todos => 'TODAS',
  EstadoObra.creado => 'CREADO',
  EstadoObra.radicado => 'EN EJECUCIÓN',
  EstadoObra.finalizado => 'FINALIZADO',
  EstadoObra.anulado => 'ANULADO',
};
