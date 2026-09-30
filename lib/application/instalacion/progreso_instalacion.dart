import 'package:skala/domain/services/pasos_instalacion_reglas.dart';
import 'package:skala/domain/services/porcentaje_instalacion_reglas.dart';

// Refactor: reglas de pasos y % de instalación expuestas por use case;
// InstalarController ya no importa domain/services.
class ProgresoInstalacionUseCase {
  const ProgresoInstalacionUseCase();

  int get totalPasos => PasosInstalacionReglas.totalPasos;

  double normalizar(double percentage) =>
      PorcentajeInstalacionReglas.normalizar(percentage);

  // Fix: % del listado marca cantidad de pasos (compatibilidad legacy).
  Set<int> pasosDesdePorcentaje(double percentage) =>
      PasosInstalacionReglas.indicesDesdeCantidad(
        _cantidadDesdePorcentaje(percentage),
      );

  // Fix: fechas guardadas mandan; si no hay, se infiere por % (legacy).
  Set<int> pasosIniciales({
    required List<DateTime?> stepDates,
    required double percentage,
  }) {
    final fromDates = PasosInstalacionReglas.indicesDesdeFechas(stepDates);
    return fromDates.isNotEmpty ? fromDates : pasosDesdePorcentaje(percentage);
  }

  bool puedeRegistrar({
    required Set<int> completedSteps,
    required int stepIndex,
  }) => PasosInstalacionReglas.puedeRegistrar(
    pasosCompletados: completedSteps,
    indicePaso: stepIndex,
  );

  bool estaCompletado({
    required Set<int> completedSteps,
    required int stepIndex,
  }) => PasosInstalacionReglas.estaCompletado(
    pasosCompletados: completedSteps,
    indicePaso: stepIndex,
  );

  Set<int> registrarPaso({
    required Set<int> completedSteps,
    required int stepIndex,
  }) => PasosInstalacionReglas.registrarPaso(
    pasosCompletados: completedSteps,
    indicePaso: stepIndex,
  );

  double porcentajeDesdePasos(Set<int> completedSteps) =>
      PasosInstalacionReglas.porcentajeDesdePasos(completedSteps);

  double aumentar(double percentage) =>
      PorcentajeInstalacionReglas.aumentar(percentage);

  double disminuir(double percentage) =>
      PorcentajeInstalacionReglas.disminuir(percentage);

  bool puedeAumentar(double percentage) =>
      PorcentajeInstalacionReglas.puedeAumentar(percentage);

  bool puedeDisminuir(double percentage) =>
      PorcentajeInstalacionReglas.puedeDisminuir(percentage);

  static int _cantidadDesdePorcentaje(double percentage) {
    final entero = PorcentajeInstalacionReglas.porcentajeEntero(percentage);
    return (entero / PasosInstalacionReglas.incrementoEntero).round().clamp(
      0,
      PasosInstalacionReglas.totalPasos,
    );
  }
}
