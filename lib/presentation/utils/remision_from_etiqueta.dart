import 'package:skala/domain/entities/etiqueta.dart';
import 'package:skala/domain/entities/remision.dart';

// Fix: puente etiqueta escaneada → remisión para /info_estructura tras recibir
// (mismo criterio que remisionFromPushData: el detalle se carga por código).
Remision remisionFromEtiqueta(Etiqueta etiqueta) {
  return Remision(
    codigoRemision: etiqueta.consecutivoRemision,
    fechaRemision: DateTime.now(),
    estadoRemision: 0,
    nombreObra: etiqueta.nombreObra,
  );
}
