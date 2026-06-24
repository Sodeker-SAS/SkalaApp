enum EstadoObra {
  enProceso,
  finalizado;

  int get code => switch (this) {
    EstadoObra.enProceso => 1,
    EstadoObra.finalizado => 2,
  };
  static EstadoObra fromCode(int code) => switch (code) {
    1 => EstadoObra.enProceso,
    2 => EstadoObra.finalizado,
    _ => throw ArgumentError('Estado obra no válido: $code'),
  };

  static EstadoObra fromString(String raw) => fromCode(int.parse(raw.trim()));
}
