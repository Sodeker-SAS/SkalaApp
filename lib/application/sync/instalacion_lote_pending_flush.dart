import 'package:skala/core/error/app_exception.dart';
import 'package:skala/domain/repositories/instalacion_referencia_repository.dart';

/// Flush de PendingSyncEntry.typeInstalacionLote. Payload:
/// {obra, piezas: [{orden_produccion, pieza}], pasos: [...]}. Un payload
/// inválido lanza y queda en cola (no se pierde en silencio).
class InstalacionLotePendingFlush {
  InstalacionLotePendingFlush(this._repository);

  final InstalacionReferenciaRepository _repository;

  Future<void> call(Map<String, dynamic> payload) async {
    final pieces = parsePieces(payload);
    final steps = [
      for (final raw in (payload['pasos'] as List?) ?? const [])
        if (raw is String && raw.trim().isNotEmpty) raw.trim(),
    ];
    if (pieces.isEmpty || steps.isEmpty) {
      throw const ValidationException('Payload de instalación masiva inválido');
    }
    await _repository.sendQueuedBatch(pieces: pieces, steps: steps);
  }

  static List<({String productionOrder, int piece})> parsePieces(
    Map<String, dynamic> payload,
  ) {
    return [
      for (final raw in (payload['piezas'] as List?) ?? const [])
        if (raw is Map &&
            (raw['orden_produccion']?.toString().trim() ?? '').isNotEmpty &&
            raw['pieza'] is num)
          (
            productionOrder: raw['orden_produccion'].toString().trim(),
            piece: (raw['pieza'] as num).toInt(),
          ),
    ];
  }
}
