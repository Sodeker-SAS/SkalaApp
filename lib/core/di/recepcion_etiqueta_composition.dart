import 'package:skala/application/detalle_remision/validar_firma_remision.dart';
import 'package:skala/core/di/piezas_composition.dart';
import 'package:skala/domain/entities/etiqueta.dart';
import 'package:skala/domain/entities/pieza_obra.dart';
import 'package:skala/presentation/controller/recibir_etiqueta_controller.dart';

// Fix: recibir desde el escáner guarda local; se envía con la firma.
RecibirEtiquetaController createRecibirEtiquetaController(
  Etiqueta etiqueta,
  PiezaObra piece,
) {
  const validateReception = ValidarFirmaRemisionUseCase();
  return RecibirEtiquetaController(
    createEnviarRecepcionPiezaEscaneada(),
    validateReception,
    etiqueta,
    piece,
  );
}
