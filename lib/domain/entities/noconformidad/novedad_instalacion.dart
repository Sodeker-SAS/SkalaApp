// Fix: no conformidad registrada en el backend (GET /novedades/instalacion).
// Se consulta por orden_produccion, así aparece en la remisión y en la obra
// sin importar desde dónde se cargó.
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
  });

  final int code;
  final String productionOrder;
  final String description;
  final int statusCode;
  final String statusName;
  final String createdByName;
  final int attachmentsCount;
  final DateTime? date;

  // Fix: estado 1 = "Pendiente" (abierta); otro valor = cerrada/atendida.
  bool get isPending => statusCode == 1;

  bool get hasAttachments => attachmentsCount > 0;
}
