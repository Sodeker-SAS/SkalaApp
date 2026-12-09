import 'package:skala/domain/entities/installable_unit.dart';

// Instalación masiva: los mismos pasos para varias unidades
// (POST /api/v1/piezas/instalacion). Los pasos se suman a los que ya tenía
// cada unidad; nunca se quitan.
class InstalacionLote {
  const InstalacionLote({
    required this.obraCode,
    required this.units,
    required this.steps,
  });

  final String obraCode;
  final List<InstallableUnit> units;
  // Códigos de PasosInstalacionReglas.codigosPasos.
  final List<String> steps;
}

/// Cómo terminó un envío: enviado ya o guardado en la cola para cuando haya red.
enum ResultadoInstalacionLote { enviado, encolado }
