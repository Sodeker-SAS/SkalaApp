enum EstadoObra {
  // Fix: valor de UI para el chip "TODAS"; no filtra por código en el controller.
  todos,
  creado,
  radicado,
  finalizado,
  anulado;

  String get code => switch (this) {
    EstadoObra.todos => '',
    EstadoObra.creado => 'CREADO',
    EstadoObra.radicado => 'RADICADO',
    EstadoObra.finalizado => 'FINALIZADO',
    EstadoObra.anulado => 'ANULADO',
  };
  static EstadoObra fromApiEstado(String raw) {
    final valor = raw.trim().toUpperCase();
    return switch (valor) {
      'CREADO' => EstadoObra.creado,
      'RADICADO' => EstadoObra.radicado,
      'FINALIZADO' => EstadoObra.finalizado,
      'ANULADO' => EstadoObra.anulado,
      _ => EstadoObra.todos,
    };
  }

  static EstadoObra fromString(String raw) => fromApiEstado(raw.trim());
}
