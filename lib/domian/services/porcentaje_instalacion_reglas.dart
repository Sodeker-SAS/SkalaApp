import 'package:skala/domian/entities/nivel_progreso_instalacion.dart';

/// Reglas de negocio del porcentaje de instalación (escala interna 0.0–1.0).
class PorcentajeInstalacionReglas {
  const PorcentajeInstalacionReglas._();

  static const double paso = 0.1;

  static double normalizar(double porcentaje) => porcentaje.clamp(0.0, 1.0);

  static int porcentajeEntero(double porcentaje) =>
      (normalizar(porcentaje) * 100).round().clamp(0, 100);

  static String texto(double porcentaje) => '${porcentajeEntero(porcentaje)}%';

  static NivelProgresoInstalacion nivel(double porcentaje) {
    final valor = porcentajeEntero(porcentaje);
    if (valor <= 50) return NivelProgresoInstalacion.bajo;
    if (valor < 100) return NivelProgresoInstalacion.medio;
    return NivelProgresoInstalacion.completo;
  }

  static double aumentar(double porcentaje) =>
      normalizar(porcentaje + paso);

  static double disminuir(double porcentaje) =>
      normalizar(porcentaje - paso);

  static bool puedeAumentar(double porcentaje) => porcentaje < 1;

  static bool puedeDisminuir(double porcentaje) => porcentaje > 0;

  /// Umbral usado por la UI para mostrar mensaje de instalación completada.
  static bool esCasiCompleto(double porcentaje) => porcentaje >= 0.99;

  static bool mostrarRecordatorio(double porcentaje) => !esCasiCompleto(porcentaje);
}
