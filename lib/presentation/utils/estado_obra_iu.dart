import 'package:skala/domian/entities/estado_obra.dart';

String estadoObraLabel(EstadoObra estado) => switch (estado) {
  EstadoObra.enProceso => 'EN PROCESO',
  EstadoObra.finalizado => 'FINALIZADO',
};
