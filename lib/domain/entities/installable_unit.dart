import 'package:skala/domain/services/pasos_instalacion_reglas.dart';

// Unidad instalable: una pieza (OP + número) de GET /api/v1/piezas filtrada
// por referencia. En obra se identifica por su ubicación (siteLocation); OP y
// pieza son el dato secundario.
class InstallableUnit {
  const InstallableUnit({
    required this.productionOrder,
    required this.piece,
    required this.totalPieces,
    required this.description,
    required this.contractItemId,
    required this.reference,
    required this.siteLocation,
    required this.height,
    required this.width,
    required this.isReceivedAtSite,
    required this.installationPercentage,
    required this.installationStatus,
    required this.installedAt,
    this.installationSteps = const [],
    this.remissions = const [],
  });

  final String productionOrder;
  final int piece;
  final int totalPieces;
  final String description;
  final int? contractItemId;
  final String? reference;
  // OPR.ubicacion (ej. "APTO 101 ALCOBA"); null si la orden no la tiene.
  final String? siteLocation;
  // Alto y largo en mm.
  final double? height;
  final double? width;
  final bool isReceivedAtSite;
  // 0–100, como lo manda el API.
  final double installationPercentage;
  // Valor crudo de estado_instalacion; usar [status] para decidir.
  final int installationStatus;
  final DateTime? installedAt;
  // Códigos de pasos ya guardados (proceso_instalacion).
  final List<String> installationSteps;
  final List<String> remissions;

  /// Misma clave local que /instalar (OP-P{pieza}).
  String get installationKey => '$productionOrder-P$piece';

  int get percentageInt => installationPercentage.round().clamp(0, 100);

  /// 0 pendiente, 1 en proceso, 2 instalada (con la lectura de transición).
  int get status =>
      PasosInstalacionReglas.estadoLeido(installationStatus, percentageInt);

  bool get isInstalled => status == PasosInstalacionReglas.estadoInstalada;

  bool get isInProgress => status == PasosInstalacionReglas.estadoEnProceso;

  bool get isPending => status == PasosInstalacionReglas.estadoPendiente;

  /// Se puede instalar si llegó a obra y no está instalada.
  bool get canInstall => isReceivedAtSite && !isInstalled;

  InstallableUnit copyWith({
    double? installationPercentage,
    int? installationStatus,
    DateTime? installedAt,
    List<String>? installationSteps,
  }) {
    return InstallableUnit(
      productionOrder: productionOrder,
      piece: piece,
      totalPieces: totalPieces,
      description: description,
      contractItemId: contractItemId,
      reference: reference,
      siteLocation: siteLocation,
      height: height,
      width: width,
      isReceivedAtSite: isReceivedAtSite,
      installationPercentage:
          installationPercentage ?? this.installationPercentage,
      installationStatus: installationStatus ?? this.installationStatus,
      installedAt: installedAt ?? this.installedAt,
      installationSteps: installationSteps ?? this.installationSteps,
      remissions: remissions,
    );
  }
}
