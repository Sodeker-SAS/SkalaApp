import 'package:skala/domain/entities/etiqueta.dart';
import 'package:skala/domain/entities/listado_estructuras.dart';

// Fix: puente etiqueta escaneada → estructura para /instalar (mismos datos del GET etiqueta).
ListadoEstructuras estructuraDesdeEtiqueta(Etiqueta etiqueta) {
  return ListadoEstructuras(
    referencia: etiqueta.ordenProduccion,
    ubicacion: etiqueta.nombreObra,
    // Fix: API 0–100; /instalar espera fracción 0–1 (antes 45.5 → 100%).
    porcentajeInstalacion: etiqueta.porcentajeInstalacion / 100,
    // Fix: la etiqueta trae la pieza pero no el total de piezas de la OP.
    piece: etiqueta.pieza,
  );
}
