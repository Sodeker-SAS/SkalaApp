import 'package:skala/domain/entities/nivel_progreso_instalacion.dart';

// Fix: textos de chips de filtro; todos es solo UI, no lo devuelve PorcentajeInstalacionReglas.nivel.
String nivelProgresoInstalacionLabel(NivelProgresoInstalacion nivel) =>
    switch (nivel) {
      NivelProgresoInstalacion.todos => 'TODOS',
      NivelProgresoInstalacion.bajo => 'BAJO',
      NivelProgresoInstalacion.medio => 'MEDIO',
      NivelProgresoInstalacion.completo => 'COMPLETO',
    };
