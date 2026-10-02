import 'package:skala/application/detalle_remision/purgar_recepciones_completadas.dart';
import 'package:skala/application/firma/enviar_firima_remision.dart';
import 'package:skala/application/firma/guardar_firma.dart';
import 'package:skala/application/firma/purgar_firmas_completadas.dart';
import 'package:skala/application/instalacion/purgar_instalaciones_completadas.dart';
import 'package:skala/application/sync/ejecutar_mantenimiento_local.dart';
import 'package:skala/core/di/core_singletons_composition.dart';
import 'package:skala/core/di/instalar_composition.dart';
import 'package:skala/core/di/network_composition.dart';
import 'package:skala/core/di/noconformidades_composition.dart';
import 'package:skala/core/di/push_composition.dart';
import 'package:skala/core/di/scaner_composition.dart';
import 'package:skala/core/di/seguimiento_composition.dart';
import 'package:skala/core/di/sync_composition.dart';
import 'package:skala/core/di/sync_purge_composition.dart';
import 'package:skala/domain/entities/tipo_firma_remision.dart';
import 'package:skala/presentation/controller/firma_controller.dart';
import 'package:skala/presentation/controller/instalar_controller.dart';
import 'package:skala/presentation/controller/scaner_controller.dart';

export 'package:skala/core/di/auth_composition.dart';
export 'package:skala/core/di/detalle_remision_composition.dart';
export 'package:skala/core/di/network_composition.dart' show offlineModeStore;
export 'package:skala/core/di/noconformidades_composition.dart';
export 'package:skala/core/di/notificaciones_composition.dart'
    show notificacionesController;
export 'package:skala/core/di/piezas_composition.dart';
export 'package:skala/core/di/recepcion_etiqueta_composition.dart';
export 'package:skala/core/di/remisiones_composition.dart';
export 'package:skala/core/di/seguimiento_composition.dart';
export 'package:skala/core/di/sync_composition.dart';

ScanerController createScanerController() {
  // Fix: escáner busca etiqueta API (ya no remisión mock por código).
  return createScanerControllerWired(
    sessionStore: authSessionStore,
    ensureSession: ensureRemoteSession,
    database: appDatabase,
  );
}

// Fix: obra = referencia (codigo_producto); envío % vía instalar_composition + API.
InstalarController createInstalarController({
  required String obra,
  double porcentajeInicial = 0,
  String? productionOrder,
  int? piece,
  List<String> remoteStepCodes = const [],
  int? installationStatus,
}) {
  return createInstalarControllerWired(
    instalacionRepository: instalacionRepository,
    sessionStore: authSessionStore,
    ensureSession: ensureRemoteSession,
    obra: obra,
    porcentajeInicial: porcentajeInicial,
    productionOrder: productionOrder,
    piece: piece,
    remoteStepCodes: remoteStepCodes,
    installationStatus: installationStatus,
  );
}

// Fix: purga instalaciones cerradas hace 7+ días; wrapper para mantener a
// presentation importando solo app_composition (patrón del resto del DI).
PurgarInstalacionesCompletadasUseCase createPurgarInstalacionesCompletadas() =>
    createPurgarInstalacionesCompletadasWired();

// Fix: auditoría 2026-09-11 (P1) — mismos wrappers que instalación pero para
// firma/recepción, antes inexistentes (ver sync_purge_composition.dart).
PurgarFirmasCompletadasUseCase createPurgarFirmasCompletadas() =>
    createPurgarFirmasCompletadasWired(
      sessionStore: authSessionStore,
      ensureSession: ensureRemoteSession,
    );

PurgarRecepcionesCompletadasUseCase createPurgarRecepcionesCompletadas() =>
    createPurgarRecepcionesCompletadasWired(
      sessionStore: authSessionStore,
      ensureSession: ensureRemoteSession,
    );

// Refactor: auditoría 2026-09-25 (P2-2) — una sola entrada para el
// mantenimiento local que dispara el menú.
EjecutarMantenimientoLocalUseCase createEjecutarMantenimientoLocal() =>
    EjecutarMantenimientoLocalUseCase(
      syncCache: createSincronizarCacheLectura(),
      purges: {
        'instalación': createPurgarInstalacionesCompletadas().call,
        'firma': createPurgarFirmasCompletadas().call,
        'recepción': createPurgarRecepcionesCompletadas().call,
        'seguimiento': createPurgarPublicacionesSeguimientoCompletadas().call,
        // Fix: P2-1 — purga de NC, antes sin cablear.
        'no conformidad': createPurgarNoconformidadesCompletadas().call,
      },
    );

FirmaController createFirmaController({
  required TipoFirmaRemision tipo,
  required String codigoRemision,
  // Fix: observación del tab DETALLES (instalador); viaja con firma_recibe_obra.
  String observacion = '',
}) {
  final guardarFirma = GuardarFirmaUseCase(firmaRepository);
  // Fix: P1-2 auditoría — sin red, la firma queda en la cola local (igual que instalación).
  final enviarFirmaRemision = EnviarFirimaRemision(
    firmaRepository,
    pending: pendingSyncRepository,
    notifyDriverSigned: createNotifyDriverSignedUseCase(),
  );

  return FirmaController(
    guardarFirma,
    enviarFirmaRemision,
    tipo: tipo,
    codigoRemision: codigoRemision,
    observacion: observacion,
  );
}
