import 'package:skala/domain/entities/especificacion_remision.dart';

// Fix: datos falsos solo para diseño; borrar cuando exista el endpoint de
// especificación de la remisión.
const especificacionRemisionMock = EspecificacionRemision(
  reference: 'V1',
  glass: 'Templado 6 mm incoloro',
  length: '1500',
  width: '1200',
  aluminumColor: 'Negro mate',
  quantity: 4,
  installationPercentage: 35,
);
