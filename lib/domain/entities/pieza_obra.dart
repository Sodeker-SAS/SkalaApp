// Fix: pieza de GET /api/v1/piezas; la OP + número de pieza la identifican
// (el código de producto ya no se usa para recibir/instalar).
class PiezaObra {
  const PiezaObra({
    required this.productionOrder,
    required this.piece,
    required this.totalPieces,
    required this.description,
    required this.totalLabels,
    required this.location,
    required this.remissions,
    required this.obraCode,
    required this.obraName,
    required this.isReceivedAtSite,
    required this.receivedAtSiteDate,
    required this.installationPercentage,
    required this.installationStatus,
    required this.installedAt,
    this.installationSteps = const [],
    this.contractItemId,
    this.reference,
  });

  final String productionOrder;
  final int piece;
  final int totalPieces;
  final String description;
  final int totalLabels;
  // Fix: dónde está la pieza según el API (ej. "remision", "planta").
  final String location;
  final List<String> remissions;
  final String obraCode;
  final String obraName;
  // Fix: estado_recibe_obra == 1 → la pieza ya se recibió en obra.
  final bool isReceivedAtSite;
  final DateTime? receivedAtSiteDate;
  // Fix: porcentaje_instalacion del API en escala 0-100.
  final double installationPercentage;
  final int installationStatus;
  final DateTime? installedAt;
  // Fix: proceso_instalacion del API (códigos de pasos ya subidos, ej.
  // ["anclaje", "sellos"]); recupera los pasos si se borran los datos locales.
  final List<String> installationSteps;
  // Referencia arquitectónica (id_item_contrato / referencia del API); null =
  // «Sin referencia». El QR abre las unidades de esta referencia.
  final int? contractItemId;
  final String? reference;

  // Fix: una OP puede repetirse (pieza 1/8, 2/8...); RECIBIDO se guarda por
  // OP + pieza para que no se pisen entre sí.
  String get receptionKey => '$productionOrder-P$piece';
}
