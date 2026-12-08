/// Reglas de los 5 pasos de instalación (Anclaje, Aluminio, Vidrio, Sellos, Entrega).
/// Escala: cada paso = +20% → 5 pasos = 100%.
/// Fix: sin flujo secuencial; cada índice se registra de forma independiente.
class PasosInstalacionReglas {
  const PasosInstalacionReglas._();

  static const int totalPasos = 5;
  // Fix: incremento de timeline (20%), distinto del +/- de 10% en PorcentajeInstalacionReglas.
  static const int incrementoEntero = 20;
  // Fix: códigos de proceso_instalacion del API, en el orden de los pasos.
  static const List<String> codigosPasos = [
    'anclaje',
    'aluminio',
    'vidrio',
    'sellos',
    'finalizado',
  ];
  // Fix: estado_instalacion igual que Skala (InstalacionPiezaService):
  // 0 pendiente, 1 en proceso (0 < % < 100), 2 instalada (100%).
  static const int estadoPendiente = 0;
  static const int estadoEnProceso = 1;
  static const int estadoInstalada = 2;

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

  /// Fix: quita el índice (revertir un registro); no altera otros pasos.
  static Set<int> revertirPaso({
    required Set<int> pasosCompletados,
    required int indicePaso,
  }) {
    return {...pasosCompletados}..remove(indicePaso);
  }

  /// Fix: se revierte solo si está completado y aún no se guardó.
  static bool puedeRevertir({
    required Set<int> pasosCompletados,
    required Set<int> pasosGuardados,
    required int indicePaso,
  }) {
    return estaCompletado(
          pasosCompletados: pasosCompletados,
          indicePaso: indicePaso,
        ) &&
        !pasosGuardados.contains(indicePaso);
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

  /// Fix: proceso_instalacion del API → índices de pasos; ignora mayúsculas,
  /// espacios y códigos desconocidos.
  static Set<int> indicesDesdeCodigos(List<String> codigos) {
    final result = <int>{};
    for (final codigo in codigos) {
      final index = codigosPasos.indexOf(codigo.trim().toLowerCase());
      if (index >= 0) result.add(index);
    }
    return result;
  }

  /// Índices con fecha de registro (fuente de verdad tras persistir).
  static Set<int> indicesDesdeFechas(List<DateTime?> fechasPasos) {
    final result = <int>{};
    for (var i = 0; i < fechasPasos.length && i < totalPasos; i++) {
      if (fechasPasos[i] != null) result.add(i);
    }
    return result;
  }

  /// Fix: proceso_instalacion = códigos de los pasos registrados, en orden.
  static List<String> procesoDesdePasos(Set<int> pasosCompletados) {
    final indices =
        pasosCompletados.where((i) => i >= 0 && i < totalPasos).toList()
          ..sort();
    return [for (final i in indices) codigosPasos[i]];
  }

  /// Fix: estado_instalacion = 2 → instalación cerrada (no se vuelve a guardar).
  /// Transición: versiones anteriores de la app guardaban 1 al llegar al 100 %;
  /// esas piezas (1 + 100 %) también cuentan como cerradas hasta corregirlas.
  static bool instalacionCerrada(int? estado, {int porcentajeEntero = 0}) =>
      estado == estadoInstalada ||
      (estado == estadoEnProceso && porcentajeEntero >= 100);

  /// Estado como lo lee Skala (InstalacionPiezaService::estadoLeido): el %
  /// desempata las filas que guardaron versiones anteriores de la app
  /// (1 con 100 % = instalada, 0 con avance = en proceso).
  static int estadoLeido(int? estado, int porcentajeEntero) {
    if (estado == estadoInstalada || porcentajeEntero >= 100) {
      return estadoInstalada;
    }
    if (estado == estadoEnProceso || porcentajeEntero > 0) {
      return estadoEnProceso;
    }
    return estadoPendiente;
  }

  /// Fix: estado_instalacion según el % entero (0–100).
  static int estadoDesdePorcentaje(int porcentajeEntero) {
    if (porcentajeEntero >= 100) return estadoInstalada;
    if (porcentajeEntero > 0) return estadoEnProceso;
    return estadoPendiente;
  }
}
