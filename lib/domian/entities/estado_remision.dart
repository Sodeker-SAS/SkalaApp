enum EstadoRemision {
  todos,
  borrador,
  creado,
  despachado,
  enTransito,
  recibidoobra,
  anulado;

  int get code => switch (this) {
    // Fix: -1 solo para chips de filtro; no colisiona con códigos persistidos (mock usa 0).
    EstadoRemision.todos => -1,
    EstadoRemision.borrador => 0,
    EstadoRemision.creado => 1,
    EstadoRemision.despachado => 2,
    EstadoRemision.anulado => 3,
    EstadoRemision.enTransito => 4,
    EstadoRemision.recibidoobra => 5,
  };

  // Fix: fromCode desincronizado con code (2/3/0/4 mal y faltaba 5); round-trip con getter.
  static EstadoRemision fromCode(int code) => switch (code) {
    0 => EstadoRemision.borrador,
    1 => EstadoRemision.creado,
    2 => EstadoRemision.despachado,
    3 => EstadoRemision.anulado,
    4 => EstadoRemision.enTransito,
    5 => EstadoRemision.recibidoobra,
    _ => throw ArgumentError('Estado remisión no válido: $code'),
  };

  /// Compatibilidad: la UI sigue pasando `obra.estado.toString()`.
  static EstadoRemision fromString(String raw) =>
      fromCode(int.parse(raw.trim()));
}
