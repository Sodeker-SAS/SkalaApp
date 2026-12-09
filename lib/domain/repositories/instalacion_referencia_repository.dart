import 'package:skala/domain/entities/architectural_reference.dart';
import 'package:skala/domain/entities/installable_unit.dart';
import 'package:skala/domain/entities/instalacion_lote.dart';

/// Instalación por referencia arquitectónica: lectura con caché SQLite (la
/// última carga sirve sin red) y envío masivo con cola offline.
abstract class InstalacionReferenciaRepository {
  Future<List<ArchitecturalReference>> fetchReferences(String obraCode);

  /// Unidades de una referencia; [contractItemId] null = «Sin referencia».
  Future<List<InstallableUnit>> fetchUnits({
    required String obraCode,
    required int? contractItemId,
  });

  /// Envía un lote (máx. 100 unidades) o lo encola si no hay red. Un rechazo
  /// del servidor (422) se lanza como ValidationException, sin encolar.
  Future<ResultadoInstalacionLote> installBatch(InstalacionLote lote);

  /// Reenvío desde la cola offline: directo al API, sin volver a encolar.
  Future<void> sendQueuedBatch({
    required List<({String productionOrder, int piece})> pieces,
    required List<String> steps,
  });
}
