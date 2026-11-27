import 'package:skala/domain/entities/etiqueta.dart';
import 'package:skala/domain/entities/listado_estructuras.dart';
import 'package:skala/domain/entities/pieza_obra.dart';
import 'package:skala/domain/services/porcentaje_instalacion_reglas.dart';

// Fix: puente etiqueta escaneada → estructura para /instalar (mismos datos del GET etiqueta).
// Fix: con la pieza de /piezas (consultada al escanear) viajan los pasos ya
// subidos (proceso_instalacion).
ListadoEstructuras estructuraDesdeEtiqueta(
  Etiqueta etiqueta, {
  PiezaObra? piece,
}) {
  return ListadoEstructuras(
    referencia: etiqueta.ordenProduccion,
    ubicacion: etiqueta.nombreObra,
    // Fix: API 0–100; /instalar espera fracción 0–1 (antes 45.5 → 100%).
    porcentajeInstalacion: PorcentajeInstalacionReglas.desdeEscalaApi(
      etiqueta.porcentajeInstalacion,
    ),
    // Fix: la etiqueta trae la pieza pero no el total de piezas de la OP.
    piece: etiqueta.pieza,
    installationSteps: piece?.installationSteps ?? const [],
    installationStatus: piece?.installationStatus,
  );
}
