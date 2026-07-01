class Instalacion {
  const Instalacion({
    required this.obra,
    required this.porcentaje,
  });

  final String obra;
  /// Escala interna 0.0–1.0 (10% = 0.1).
  final double porcentaje;
}
