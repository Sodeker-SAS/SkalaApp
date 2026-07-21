/// Reglas de los 5 pasos de instalación (Anclaje → Entrega).
/// Escala: cada paso = +20% → 5 pasos = 100%.
class PasosInstalacionReglas {
  const PasosInstalacionReglas._();

  static const int totalPasos = 5;
  // Fix: incremento de timeline (20%), distinto del +/- de 10% en PorcentajeInstalacionReglas.
  static const int incrementoEntero = 20;

  /// Índice del único botón habilitado (0..4), o `null` si ya están todos hechos.
  static int? indiceActivo(int pasosCompletados) {
    final n = pasosCompletados.clamp(0, totalPasos);
    if (n >= totalPasos) return null;
    return n;
  }

  /// El paso [indicePaso] se puede pulsar solo si es el siguiente en orden.
  static bool puedeRegistrar({
    required int pasosCompletados,
    required int indicePaso,
  }) {
    return indiceActivo(pasosCompletados) == indicePaso;
  }

  /// Ya se registró → botón bloqueado (hecho).
  static bool estaCompletado({
    required int pasosCompletados,
    required int indicePaso,
  }) {
    return indicePaso < pasosCompletados.clamp(0, totalPasos);
  }

  /// Avanza un paso; no pasa de [totalPasos].
  static int registrarPaso(int pasosCompletados) {
    final n = pasosCompletados.clamp(0, totalPasos);
    if (n >= totalPasos) return n;
    return n + 1;
  }

  /// % interno 0.0–1.0 a partir de cuántos pasos se completaron.
  static double porcentajeDesdePasos(int pasosCompletados) {
    final n = pasosCompletados.clamp(0, totalPasos);
    return (n * incrementoEntero).clamp(0, 100) / 100.0;
  }
}
