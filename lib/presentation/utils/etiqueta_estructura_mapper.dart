import 'package:skala/domain/entities/etiqueta.dart';
import 'package:skala/domain/entities/listado_estructuras.dart';

// Fix: puente etiqueta escaneada → estructura para /instalar (mismos datos del GET etiqueta).
ListadoEstructuras estructuraDesdeEtiqueta(Etiqueta etiqueta) {
  return ListadoEstructuras(
    referencia: etiqueta.ordenProduccion,
    ubicacion: etiqueta.nombreObra,
    porcentajeInstalacion: etiqueta.porcentajeInstalacion,
  );
}
