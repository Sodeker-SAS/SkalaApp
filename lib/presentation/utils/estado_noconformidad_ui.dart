import 'package:skala/domian/entities/estado_noconformidad.dart';

// Fix: textos de pantalla fuera del dominio; 1 = no resuelto, 2 = resuelto.
String estadoNoconformidadLabel(EstadoNoconformidad estado) => switch (estado) {
  EstadoNoconformidad.noResuelto => 'NO RESUELTO',
  EstadoNoconformidad.resuelto => 'RESUELTO',
};
