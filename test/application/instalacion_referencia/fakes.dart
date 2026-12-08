import 'package:skala/domain/entities/architectural_reference.dart';
import 'package:skala/domain/entities/installable_unit.dart';
import 'package:skala/domain/entities/instalacion_lote.dart';
import 'package:skala/domain/repositories/instalacion_referencia_repository.dart';

InstallableUnit unidad({
  String op = 'OP-1',
  int pieza = 1,
  String? ubicacion,
  bool recibida = true,
  double porcentaje = 0,
  int estado = 0,
  List<String> pasos = const [],
  int? item = 10,
}) => InstallableUnit(
  productionOrder: op,
  piece: pieza,
  totalPieces: 4,
  description: 'VENTANA',
  contractItemId: item,
  reference: item == null ? null : 'V-1',
  siteLocation: ubicacion,
  height: 1200,
  width: 800,
  isReceivedAtSite: recibida,
  installationPercentage: porcentaje,
  installationStatus: estado,
  installedAt: null,
  installationSteps: pasos,
);

class FakeInstalacionReferenciaRepository
    implements InstalacionReferenciaRepository {
  List<ArchitecturalReference> references = const [];
  List<InstallableUnit> units = const [];
  final List<InstalacionLote> sentBatches = [];
  ResultadoInstalacionLote result = ResultadoInstalacionLote.enviado;

  @override
  Future<List<ArchitecturalReference>> fetchReferences(String obraCode) async =>
      references;

  @override
  Future<List<InstallableUnit>> fetchUnits({
    required String obraCode,
    required int? contractItemId,
  }) async => units;

  @override
  Future<ResultadoInstalacionLote> installBatch(InstalacionLote lote) async {
    sentBatches.add(lote);
    return result;
  }

  @override
  Future<void> sendQueuedBatch({
    required List<({String productionOrder, int piece})> pieces,
    required List<String> steps,
  }) async {}
}
