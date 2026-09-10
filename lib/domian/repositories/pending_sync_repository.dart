/// Fix: contrato de cola local; domain sin Flutter/HTTP/SQL.
abstract class PendingSyncRepository {
  Future<List<PendingSyncEntry>> listPending();

  Future<void> enqueue(PendingSyncEntry entry);

  Future<void> remove(String id);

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
  // Fix: tercer tipo de escritura crítica que puede fallar sin red (P1-2 auditoría).
  static const typeFirma = 'firma';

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
