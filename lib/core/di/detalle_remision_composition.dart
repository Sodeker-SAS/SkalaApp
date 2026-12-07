import 'package:skala/application/detalle_remision/cargar_detalle_remision_general.dart';
import 'package:skala/application/detalle_remision/cargar_detalles_remision_detalles.dart';
import 'package:skala/application/detalle_remision/obtener_recepcion_local.dart';
import 'package:skala/application/detalle_remision/recepcion_en_cola.dart';
import 'package:skala/application/detalle_remision/validar_firma_remision.dart';
import 'package:skala/application/firma/obtener_firma.dart';
import 'package:skala/application/piezas/enviar_recibe_obra.dart';
import 'package:skala/application/firma/obtener_siguiente_firma.dart';
import 'package:skala/application/remisiones/obtener_estado_remision.dart';
import 'package:skala/core/di/core_singletons_composition.dart';
import 'package:skala/core/di/network_composition.dart';
import 'package:skala/core/di/noconformidades_composition.dart';
import 'package:skala/core/di/remisiones_composition.dart';
import 'package:skala/data/obras/repositories/detalle_remision_general_repository_impl.dart';
import 'package:skala/data/obras/repositories/detalles_remision_detalles_repository_impl.dart';
import 'package:skala/presentation/controller/detalles_remision_controller.dart';
import 'package:skala/presentation/controller/detalles_remision_detalles_controller.dart';

InfoEstucturaController createInfoEstructuraController() {
  // Fix: detalle real vía remote + cache (ya no mocks InfoEstructura/Detalles).
  final generalRepository = DetalleRemisionGeneralRepositoryImpl(
    remisionDetalleFetchCache,
  );
  final cargarGeneral = CargarDetalleRemisionGeneral(generalRepository);

  final detallesRepository = DetallesRemisionDetallesRepositoryImpl(
    remisionDetalleFetchCache,
  );
  final cargarDetalles = CargarDetallesRemisionDetalles(detallesRepository);
  // Fix: lectura de firmas cacheadas (transportado + recibido).
  final obtenerFirma = ObtenerFirmaUseCase(firmaRepository);
  const getNextSignatureSlot = ObtenerSiguienteFirmaUseCase();

  return InfoEstucturaController(
    cargarGeneral,
    cargarDetalles,
    obtenerFirma,
    getNextSignatureSlot,
    // Fix: estado actual para la fila ESTADO de GENERAL.
    ObtenerEstadoRemisionUseCase(
      createRemisionRepository(),
      createBuscarRemisionPorCodigoUseCase(),
    ),
  );
}

DetallesRemisionDetallesController createDetallesRemisionDetallesController() {
  const validarFirmaRemision = ValidarFirmaRemisionUseCase();
  // Fix: recepción por OP (POST /piezas/recibe-obra) + leer local para lock.
  final enviarRecibeObra = EnviarRecibeObraUseCase(recibeObraRepository);
  final obtenerRecepcionLocal = ObtenerRecepcionLocalUseCase(
    recepcionRemisionRepository,
  );
  return DetallesRemisionDetallesController(
    validarFirmaRemision,
    enviarRecibeObra,
    obtenerRecepcionLocal,
    createEnviarNoconformidadRecepcion(),
    // Fix: recepción local fuera de la cola = rechazada → reenvío automático.
    RecepcionEnColaUseCase(pendingSyncRepository),
  );
}
