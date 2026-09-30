import 'package:skala/application/detalle_remision/validar_firma_remision.dart';
import 'package:skala/application/etiquetas/enviar_recepcion_etiqueta.dart';
import 'package:skala/core/di/core_singletons_composition.dart';
import 'package:skala/domain/entities/etiqueta.dart';
import 'package:skala/presentation/controller/recibir_etiqueta_controller.dart';

RecibirEtiquetaController createRecibirEtiquetaController(Etiqueta etiqueta) {
  final enviarRecepcion = EnviarRecepcionEtiquetaUseCase(
    recepcionRemisionRepository,
  );
  const validateReception = ValidarFirmaRemisionUseCase();
  return RecibirEtiquetaController(
    enviarRecepcion,
    validateReception,
    etiqueta,
  );
}
