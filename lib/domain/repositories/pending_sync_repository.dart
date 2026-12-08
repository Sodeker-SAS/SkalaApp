/// Fix: contrato de cola local; domain sin Flutter/HTTP/SQL.
abstract class PendingSyncRepository {
  Future<List<PendingSyncEntry>> listPending();

  Future<void> enqueue(PendingSyncEntry entry);

  // Fix: recibe la entrada enviada (no solo el id) para borrarla solo si no
  // cambió mientras se enviaba; una versión nueva con el mismo id se conserva.
  Future<void> remove(PendingSyncEntry entry);

  Future<int> count();
}

/// Fix: entrada genérica de sync; payload JSON-serializable.
class PendingSyncEntry {
  const PendingSyncEntry({
    required this.id,
    required this.type,
    required this.payload,
    required this.createdAtIso,
  });

  final String id;
  final String type;
  final Map<String, dynamic> payload;
  final String createdAtIso;

  static const typeRecepcion = 'recepcion';
  static const typePorcentaje = 'porcentaje';
  static const typeFirma = 'firma';
  static const typeSeguimiento = 'seguimiento';
  static const typeNoconformidad = 'noconformidad';
  // Fix: POST /api/v1/piezas/recibe-obra (recepción por OP del tab Detalles).
  static const typeRecibeObra = 'recibe_obra';
  // POST /api/v1/piezas/instalacion (instalación masiva por referencia).
  static const typeInstalacionLote = 'instalacion_lote';

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type,
    'payload': payload,
    'createdAtIso': createdAtIso,
  };

  factory PendingSyncEntry.fromJson(Map<String, dynamic> json) {
    final payloadRaw = json['payload'];
    return PendingSyncEntry(
      id: json['id'] as String? ?? '',
      type: json['type'] as String? ?? '',
      payload: payloadRaw is Map<String, dynamic>
          ? payloadRaw
          : <String, dynamic>{},
      createdAtIso: json['createdAtIso'] as String? ?? '',
    );
  }
}
