import 'package:flutter/material.dart';
import 'package:skala/presentation/theme/app_color.dart';

// Fix: porcentaje interno es double 0–1; la UI debe mostrar entero sin decimales (0% no 0.0%).
String porcentajeTexto(double porcentaje) =>
    '${(porcentaje * 100).round()}%';

/// Convierte 0.0–1.0 a entero 0–100 para comparar rangos de color.
int _porcentajeEntero(double porcentaje) =>
    (porcentaje * 100).round().clamp(0, 100);

// Fix: las comparaciones deben usar 0–100 (entero), no el decimal 0.0–1.0 directamente.
Color colorBadgePorcentaje(double porcentaje) {
  final valor = _porcentajeEntero(porcentaje);

  if (valor <= 50) {
    return AppColors.danger.withValues(alpha: 0.5);
  }
  if (valor < 100) {
    return AppColors.warning.withValues(alpha: 0.5);
  }
  return AppColors.success;
}

const double pasoPorcentaje = 0.1; // 10% en escala interna 0.0–1.0

double aumentarPorcentaje(double porcentaje) =>
    (porcentaje + pasoPorcentaje).clamp(0.0, 1.0);

double disminuirPorcentaje(double porcentaje) =>
    (porcentaje - pasoPorcentaje).clamp(0.0, 1.0);

bool puedeAumentarPorcentaje(double porcentaje) {
  if (porcentaje >= 1) {
    return false;
  }
  return true;
}

bool puedeDisminuirPorcentaje(double porcentaje) {
  if (porcentaje <= 0) {
    return false;
  }
  return true;
}
