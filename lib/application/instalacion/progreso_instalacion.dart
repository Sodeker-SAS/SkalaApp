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

  // Fix: el % (fracción 0–1) cubre la transición 1 + 100 % = cerrada.
  bool instalacionCerrada(int? installationStatus, {double percentage = 0}) =>
      PasosInstalacionReglas.instalacionCerrada(
        installationStatus,
        porcentajeEntero: PorcentajeInstalacionReglas.porcentajeEntero(
          percentage,
        ),
      );

  // Fix: proceso_instalacion del API → índices de pasos ya subidos.
  Set<int> pasosDesdeCodigos(List<String> stepCodes) =>
      PasosInstalacionReglas.indicesDesdeCodigos(stepCodes);

  // Fix: fechas guardadas mandan; si no hay, se infiere por % (legacy). Con
  // proceso_instalacion del API se usa ese (no el %) junto a las fechas.
  Set<int> pasosIniciales({
    required List<DateTime?> stepDates,
    required double percentage,
    Set<int> remoteSteps = const {},
  }) {
    final fromDates = PasosInstalacionReglas.indicesDesdeFechas(stepDates);
    if (remoteSteps.isNotEmpty) return {...fromDates, ...remoteSteps};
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

  Set<int> revertirPaso({
    required Set<int> completedSteps,
    required int stepIndex,
  }) => PasosInstalacionReglas.revertirPaso(
    pasosCompletados: completedSteps,
    indicePaso: stepIndex,
  );

  bool puedeRevertir({
    required Set<int> completedSteps,
    required Set<int> savedSteps,
    required int stepIndex,
  }) => PasosInstalacionReglas.puedeRevertir(
    pasosCompletados: completedSteps,
    pasosGuardados: savedSteps,
    indicePaso: stepIndex,
  );

  // Fix: pasos ya guardados al abrir. Registro anterior a pasos_guardados (null)
  // o pasos sin fecha local (vienen del % del backend) cuentan como guardados.
  Set<int> pasosGuardadosIniciales({
    required Set<int> completedSteps,
    required List<DateTime?> stepDates,
    Set<int>? storedSavedSteps,
  }) {
    if (storedSavedSteps == null) return {...completedSteps};
    final withoutDate = completedSteps.where(
      (i) => i >= stepDates.length || stepDates[i] == null,
    );
    return {...storedSavedSteps, ...withoutDate};
  }

  double porcentajeDesdePasos(Set<int> completedSteps) =>
      PasosInstalacionReglas.porcentajeDesdePasos(completedSteps);

  static int _cantidadDesdePorcentaje(double percentage) {
    final entero = PorcentajeInstalacionReglas.porcentajeEntero(percentage);
    return (entero / PasosInstalacionReglas.incrementoEntero).round().clamp(
      0,
      PasosInstalacionReglas.totalPasos,
    );
  }
}
