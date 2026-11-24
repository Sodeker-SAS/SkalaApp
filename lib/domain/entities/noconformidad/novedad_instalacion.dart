// Fix: no conformidad registrada en el backend (GET /novedades/instalacion).
// Se consulta por codigo_remision; `remisions` viene del backend, así una NC
// aparece en la remisión y en la obra sin importar desde dónde se cargó.
class NovedadInstalacion {
  const NovedadInstalacion({
    required this.code,
    required this.productionOrder,
    required this.description,
    required this.statusCode,
    required this.statusName,
    required this.createdByName,
    required this.attachmentsCount,
    this.date,
    this.remisions = const [],
  });

  final int code;
  final String productionOrder;
  final String description;
  final int statusCode;
  final String statusName;
  final String createdByName;
  final int attachmentsCount;
  final DateTime? date;
  // Fix: remisiones a las que pertenece la NC (campo `remisiones` del API).
  final List<String> remisions;

  // Fix: estado 1 = "Pendiente" (abierta); otro valor = cerrada/atendida.
  bool get isPending => statusCode == 1;

  bool get hasAttachments => attachmentsCount > 0;

  // Fix: une las remisiones del API con las consultadas donde apareció la NC
  // (si el backend las omite, el tab de la obra sigue mostrando la remisión).
  NovedadInstalacion withRemisions(Iterable<String> extra) {
    final merged = {...remisions, ...extra}.toList()..sort();
    return NovedadInstalacion(
      code: code,
      productionOrder: productionOrder,
      description: description,
      statusCode: statusCode,
      statusName: statusName,
      createdByName: createdByName,
      attachmentsCount: attachmentsCount,
      date: date,
      remisions: merged,
    );
  }
}
