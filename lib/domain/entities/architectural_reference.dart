// Referencia arquitectónica de una obra (V-1, PV-2…) de
// GET /api/v1/obras/{codigo_obra}/referencias, con el avance de sus piezas.
// contractItemId null = grupo «Sin referencia» (órdenes sin ítem válido).
class ArchitecturalReference {
  const ArchitecturalReference({
    required this.contractItemId,
    required this.reference,
    required this.series,
    required this.location,
    required this.orders,
    required this.total,
    required this.received,
    required this.pendingInstall,
    required this.inProgress,
    required this.installed,
  });

  final int? contractItemId;
  final String? reference;
  final String? series;
  // Ubicación de la línea de contrato (campo8), ej. "ALCOBA PRINCIPAL".
  final String? location;
  final int orders;
  // Todas las piezas de sus órdenes (cantidad_estructuras).
  final int total;
  final int received;
  // Recibidas en obra sin ningún paso.
  final int pendingInstall;
  final int inProgress;
  final int installed;

  bool get isUnreferenced => contractItemId == null;

  String get displayName => isUnreferenced
      ? 'Sin referencia'
      : (reference?.trim().isNotEmpty ?? false)
      ? reference!.trim()
      : 'Referencia $contractItemId';

  /// Recibidas que aún faltan por instalar (pendientes + en proceso).
  int get toInstall => pendingInstall + inProgress;

  bool get isComplete => total > 0 && installed >= total;

  /// Clave de caché/filtro: 'ref-{id}' o 'sin-referencia'.
  String get key => isUnreferenced ? 'sin-referencia' : 'ref-$contractItemId';
}
