// Fix: seguimiento registrado en el backend (GET /seguimientos/instalacion).
class SeguimientoObra {
  const SeguimientoObra({
    required this.code,
    required this.description,
    required this.createdAt,
    required this.createdByName,
    required this.typeName,
    required this.attachmentCount,
    this.remisionCode,
  });

  final int code;
  final String description;
  // Fix: el backend manda solo fecha (sin hora); null si no se pudo leer.
  final DateTime? createdAt;
  final String createdByName;
  final String typeName;
  final int attachmentCount;
  final String? remisionCode;

  bool get hasAttachments => attachmentCount > 0;

  bool get isFromRemision => remisionCode != null && remisionCode!.isNotEmpty;
}
