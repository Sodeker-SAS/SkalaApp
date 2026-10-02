class Instalacion {
  const Instalacion({
    required this.obra,
    required this.porcentaje,
    this.fechasPasos = const [],
    this.syncedAt,
    this.pasosGuardados,
  });

  final String obra;

  /// Escala interna 0.0–1.0 (10% = 0.1).
  final double porcentaje;

  // Fix: marca de tiempo por paso del timeline (Anclaje…Entrega); null = sin registro.
  final List<DateTime?> fechasPasos;

  // Fix: cuándo el API confirmó este porcentaje; null = solo local o pendiente
  // de envío. Se usa para decidir si ya es seguro purgar el registro local.
  final DateTime? syncedAt;

  // Fix: índices de pasos ya enviados con "Guardar instalación"; no se pueden
  // revertir. null = registro anterior a este dato (todo lo completado cuenta
  // como guardado).
  final Set<int>? pasosGuardados;
}
