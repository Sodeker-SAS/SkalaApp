/// Reglas de los 5 pasos de instalación (Anclaje, Aluminio, Vidrio, Sellos, Entrega).
/// Escala: cada paso = +20% → 5 pasos = 100%.
/// Fix: sin flujo secuencial; cada índice se registra de forma independiente.
class PasosInstalacionReglas {
  const PasosInstalacionReglas._();

  static const int totalPasos = 5;
  // Fix: incremento de timeline (20%), distinto del +/- de 10% en PorcentajeInstalacionReglas.
  static const int incrementoEntero = 20;

  static bool estaCompletado({
    required Set<int> pasosCompletados,
    required int indicePaso,
  }) {
    return pasosCompletados.contains(indicePaso);
  }

  /// Se puede registrar si el índice es válido y aún no está hecho.
  static bool puedeRegistrar({
    required Set<int> pasosCompletados,
    required int indicePaso,
  }) {
    if (indicePaso < 0 || indicePaso >= totalPasos) return false;
    return !estaCompletado(
      pasosCompletados: pasosCompletados,
      indicePaso: indicePaso,
    );
  }

  /// Marca el índice como hecho; no altera otros pasos.
  static Set<int> registrarPaso({
    required Set<int> pasosCompletados,
    required int indicePaso,
  }) {
    if (indicePaso < 0 || indicePaso >= totalPasos) {
      return Set<int>.from(pasosCompletados);
    }
    return {...pasosCompletados, indicePaso};
  }

  /// % interno 0.0–1.0 según cuántos índices distintos están hechos.
  static double porcentajeDesdePasos(Set<int> pasosCompletados) {
    final n = pasosCompletados
        .where((i) => i >= 0 && i < totalPasos)
        .length
        .clamp(0, totalPasos);
    return (n * incrementoEntero).clamp(0, 100) / 100.0;
  }

  /// Compatibilidad: % legacy (40% ≈ 2 pasos) → primeros N índices.
  static Set<int> indicesDesdeCantidad(int cantidad) {
    final n = cantidad.clamp(0, totalPasos);
    return {for (var i = 0; i < n; i++) i};
  }

  /// Índices con fecha de registro (fuente de verdad tras persistir).
  static Set<int> indicesDesdeFechas(List<DateTime?> fechasPasos) {
    final result = <int>{};
    for (var i = 0; i < fechasPasos.length && i < totalPasos; i++) {
      if (fechasPasos[i] != null) result.add(i);
    }
    return result;
  }
}
