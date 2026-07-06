enum EstadoRemision {
  todos,
  creado,
  enTransito,
  finalizado,
  anulado;

  int get code => switch (this) {
    // Fix: -1 solo para chips de filtro; no colisiona con códigos persistidos (mock usa 0).
    EstadoRemision.todos => -1,
    EstadoRemision.creado => 1,
    EstadoRemision.enTransito => 2,
    EstadoRemision.finalizado => 3,
    EstadoRemision.anulado => 4,
  };

  // Fix: fromCode solo mapea estados de API/mock; TODOS es exclusivo de la UI de filtro.
  static EstadoRemision fromCode(int code) => switch (code) {
    1 => EstadoRemision.creado,
    2 => EstadoRemision.enTransito,
    3 => EstadoRemision.finalizado,
    0 || 4 => EstadoRemision.anulado,
    _ => throw ArgumentError('Estado remisión no válido: $code'),
  };

  /// Compatibilidad: la UI sigue pasando `obra.estado.toString()`.
  static EstadoRemision fromString(String raw) =>
      fromCode(int.parse(raw.trim()));
}
