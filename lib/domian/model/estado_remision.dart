enum EstadoRemision {
  creado,
  enTransito,
  finalizado,
  anulado;

  int get code => switch (this) {
    EstadoRemision.creado => 1,
    EstadoRemision.enTransito => 2,
    EstadoRemision.finalizado => 3,
    EstadoRemision.anulado => 4,
  };
  String get codeLowe => name.toLowerCase();
  String get labelUi => switch (this) {
    EstadoRemision.creado => 'Creado',
    EstadoRemision.enTransito => 'En transito',
    EstadoRemision.finalizado => 'Finalizado',
    EstadoRemision.anulado => 'Anulado',
  };

  static EstadoRemision fromString(String raw) {
    final s = raw.toLowerCase();
    return switch (s) {
      '1' || 'Creado' => EstadoRemision.creado,
      '2' || 'En transito' => EstadoRemision.enTransito,
      '3' || 'Finalizado' => EstadoRemision.finalizado,
      '0' || 'Anulado' => EstadoRemision.anulado,
      _ => throw Exception('Estado remision no válido: $raw'),
    };
  }
}
