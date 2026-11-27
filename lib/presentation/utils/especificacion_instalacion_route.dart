import 'package:skala/domain/entities/especificacion_remision.dart';
import 'package:skala/domain/entities/listado_estructuras.dart';
import 'package:skala/domain/services/porcentaje_instalacion_reglas.dart';

// Fix: arma el argumento de /instalar desde la especificación; medidas en
// mm → m porque el panel de /instalar muestra metros.
ListadoEstructuras especificacionToInstalacion(
  EspecificacionRemision specification,
) {
  return ListadoEstructuras(
    // Fix: sin OP real, la referencia hace de clave del avance local.
    referencia: specification.reference,
    structureReference: specification.reference,
    vidrio: specification.glass,
    color: specification.aluminumColor,
    quantity: specification.quantity,
    alto: _millimetersToMeters(specification.length),
    ancho: _millimetersToMeters(specification.width),
    // Fix: entidad en 0–100; /instalar espera fracción 0–1.
    porcentajeInstalacion: PorcentajeInstalacionReglas.desdeEscalaApi(
      specification.installationPercentage,
    ),
  );
}

double? _millimetersToMeters(String value) {
  final millimeters = double.tryParse(value);
  return millimeters == null ? null : millimeters / 1000;
}
