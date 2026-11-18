import 'package:skala/domain/repositories/pending_sync_repository.dart';

/// Fix: indica si la recepción de la remisión espera en la cola de sync. Una
/// recepción local sin sincronizar y fuera de la cola fue rechazada por el
/// backend antes de encolar todo rechazo: se reenvía automáticamente.
class RecepcionEnColaUseCase {
  RecepcionEnColaUseCase(this._pending);

  final PendingSyncRepository _pending;

  Future<bool> call(String codigoRemision) async {
    final code = codigoRemision.trim().toUpperCase();
    if (code.isEmpty) return false;
    final items = await _pending.listPending();
    return items.any(
      (entry) =>
          (entry.type == PendingSyncEntry.typeRecibeObra ||
              entry.type == PendingSyncEntry.typeRecepcion) &&
          (entry.payload['codigoRemision']?.toString() ?? '')
                  .trim()
                  .toUpperCase() ==
              code,
    );
  }
}
