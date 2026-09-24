// Fix: seguimiento registrado en el backend (GET /seguimientos/instalacion).
class SeguimientoObra {
  const SeguimientoObra({
    required this.code,
    required this.description,
    required this.createdAt,
    required this.createdByName,
    required this.typeName,
    required this.attachmentCount,
  });

  final int code;
  final String description;
  // Fix: el backend manda solo fecha (sin hora); null si no se pudo leer.
  final DateTime? createdAt;
  final String createdByName;
  final String typeName;
  final int attachmentCount;

  bool get hasAttachments => attachmentCount > 0;
}
