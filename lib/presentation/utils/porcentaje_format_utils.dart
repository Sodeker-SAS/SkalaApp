import 'package:flutter/material.dart';
import 'package:skala/domian/entities/nivel_progreso_instalacion.dart';
import 'package:skala/domian/services/porcentaje_instalacion_reglas.dart';
import 'package:skala/presentation/theme/app_color.dart';

// Refactor: solo mapeo visual; las reglas de paso y umbrales viven en domian.
String porcentajeTexto(double porcentaje) =>
    PorcentajeInstalacionReglas.texto(porcentaje);

NivelProgresoInstalacion nivelPorcentajeInstalacion(double porcentaje) =>
    PorcentajeInstalacionReglas.nivel(porcentaje);

Color colorBadgePorcentaje(double porcentaje) {
  return switch (PorcentajeInstalacionReglas.nivel(porcentaje)) {
    NivelProgresoInstalacion.bajo => AppColors.danger,
    NivelProgresoInstalacion.medio => AppColors.warning,
    NivelProgresoInstalacion.completo => AppColors.success,
  };
}

bool esInstalacionCasiCompleta(double porcentaje) =>
    PorcentajeInstalacionReglas.esCasiCompleto(porcentaje);

bool mostrarRecordatorioInstalacion(double porcentaje) =>
    PorcentajeInstalacionReglas.mostrarRecordatorio(porcentaje);

bool iconoAdvertenciaInstalacion(double porcentaje) =>
    PorcentajeInstalacionReglas.mostrarIconoAdvertencia(porcentaje);

// Fix: delegados de presentación; la página no importa domian directamente.
double aumentarPorcentaje(double porcentaje) =>
    PorcentajeInstalacionReglas.aumentar(porcentaje);

double disminuirPorcentaje(double porcentaje) =>
    PorcentajeInstalacionReglas.disminuir(porcentaje);

bool puedeAumentarPorcentaje(double porcentaje) =>
    PorcentajeInstalacionReglas.puedeAumentar(porcentaje);

bool puedeDisminuirPorcentaje(double porcentaje) =>
    PorcentajeInstalacionReglas.puedeDisminuir(porcentaje);
