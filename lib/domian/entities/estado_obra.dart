enum EstadoObra {
  // Fix: valor de UI para el chip "TODAS"; no filtra por código en el controller.
  todos,
  enProceso,
  finalizado;

  int get code => switch (this) {
    EstadoObra.todos => 0,
    EstadoObra.enProceso => 1,
    EstadoObra.finalizado => 2,
  };
  static EstadoObra fromCode(int code) => switch (code) {
    0 => EstadoObra.todos,
    1 => EstadoObra.enProceso,
    2 => EstadoObra.finalizado,
    _ => throw ArgumentError('Estado obra no válido: $code'),
  };

  static EstadoObra fromString(String raw) => fromCode(int.parse(raw.trim()));
}
