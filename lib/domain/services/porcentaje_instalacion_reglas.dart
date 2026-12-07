import 'package:skala/domain/entities/nivel_progreso_instalacion.dart';

/// Reglas de negocio del porcentaje de instalación (escala interna 0.0–1.0).
class PorcentajeInstalacionReglas {
  const PorcentajeInstalacionReglas._();

  static const double paso = 0.1;
  static const int _pasoEntero = 10;

  static double normalizar(double porcentaje) => porcentaje.clamp(0.0, 1.0);

  // Refactor: API/entidades en 0–100 → escala interna 0–1 (centralizado).
  static double desdeEscalaApi(double porcentajeApi) => porcentajeApi / 100;

  // Fix: pasos en enteros evitan 0.999… tras sumar 0.1 diez veces (muestra 100% pero + activo).
  static double _desdeEntero(int valor) => normalizar(valor / 100.0);

  static int porcentajeEntero(double porcentaje) =>
      (normalizar(porcentaje) * 100).round().clamp(0, 100);

  static String texto(double porcentaje) => '${porcentajeEntero(porcentaje)}%';

  static NivelProgresoInstalacion nivel(double porcentaje) {
    final valor = porcentajeEntero(porcentaje);
    if (valor <= 50) return NivelProgresoInstalacion.bajo;
    if (valor < 100) return NivelProgresoInstalacion.medio;
    return NivelProgresoInstalacion.completo;
  }

  static double aumentar(double porcentaje) {
    final actual = porcentajeEntero(porcentaje);
    return _desdeEntero((actual + _pasoEntero).clamp(0, 100));
  }

  static double disminuir(double porcentaje) {
    final actual = porcentajeEntero(porcentaje);
    return _desdeEntero((actual - _pasoEntero).clamp(0, 100));
  }

  static bool puedeAumentar(double porcentaje) =>
      porcentajeEntero(porcentaje) < 100;

  static bool puedeDisminuir(double porcentaje) =>
      porcentajeEntero(porcentaje) > 0;

  /// Umbral usado por la UI para mostrar mensaje de instalación completada.
  static bool esCasiCompleto(double porcentaje) =>
      porcentajeEntero(porcentaje) >= 100;

  static bool mostrarRecordatorio(double porcentaje) =>
      !esCasiCompleto(porcentaje);

  // Fix: mismo umbral que colorBadge (nivel bajo ≤ 50%), no 60% hardcodeado en UI.
  static bool mostrarIconoAdvertencia(double porcentaje) =>
      nivel(porcentaje) == NivelProgresoInstalacion.bajo;
}
