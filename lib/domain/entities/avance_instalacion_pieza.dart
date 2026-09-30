// Fix: body de POST /api/v1/orden-produccion/{op}/pieza/{pieza}/porcentaje-instalacion;
// el avance ahora es por pieza (antes por OP en /etiqueta/{codigo}).
class AvanceInstalacionPieza {
  const AvanceInstalacionPieza({
    required this.productionOrder,
    required this.piece,
    required this.percentage,
    required this.status,
    required this.steps,
  });

  final String productionOrder;
  final int piece;
  // Fix: escala del API 0–100.
  final double percentage;
  // Fix: 1 = instalada (100%), 0 = pendiente.
  final int status;
  // Fix: códigos de pasos registrados (ej. ["anclaje", "aluminio"]).
  final List<String> steps;
}
