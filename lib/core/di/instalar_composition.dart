import 'package:skala/application/instalacion/cargar_instalacion.dart';
import 'package:skala/application/instalacion/enviar_avance_instalacion_pieza.dart';
import 'package:skala/application/instalacion/enviar_porcentaje_instalacion.dart';
import 'package:skala/application/instalacion/guardar_instalacion.dart';
import 'package:skala/application/instalacion/guardar_instalacion_local.dart';
import 'package:skala/application/instalacion/progreso_instalacion.dart';
import 'package:skala/application/instalacion/purgar_instalaciones_completadas.dart';
import 'package:skala/core/auth/auth_session_store.dart';
import 'package:skala/core/auth/ensure_remote_session.dart';
import 'package:skala/core/di/core_singletons_composition.dart';
import 'package:skala/core/di/network_composition.dart';
import 'package:skala/core/network/authorized_request.dart';
import 'package:skala/data/auth/etiqueta/datasources/etiqueta_remote_datasource.dart';
import 'package:skala/data/auth/etiqueta/repositories/etiqueta_repository_impl.dart';
import 'package:skala/data/instalacion/datasources/instalacion_local_datasource.dart';
import 'package:skala/data/instalacion/datasources/instalacion_pieza_remote_datasource.dart';
import 'package:skala/data/instalacion/repositories/instalacion_pieza_repository_impl.dart';
import 'package:skala/data/instalacion/repositories/instalacion_repository_impl.dart';
import 'package:skala/domain/repositories/instalacion_repository.dart';
import 'package:skala/presentation/controller/instalar_controller.dart';

/// Fix: DI de Instalar fuera de app_composition (≤300 líneas) + envío de % API.
InstalarController createInstalarControllerWired({
  required InstalacionRepository instalacionRepository,
  required AuthSessionStore sessionStore,
  required EnsureRemoteSession ensureSession,
  required String obra,
  double porcentajeInicial = 0,
  String? productionOrder,
  int? piece,
  List<String> remoteStepCodes = const [],
  int? installationStatus,
}) {
  // Fix: renovación de token + reintento ante 401 en todas las peticiones.
  final authorized = AuthorizedRequest(sessionStore, ensureSession);
  final etiquetaRemote = EtiquetaRemoteDatasource(authorized: authorized);
  final etiquetaRepository = EtiquetaRepositoryImpl(
    etiquetaRemote,
    ensureSession,
  );
  final enviarPorcentaje = EnviarPorcentajeInstalacionUseCase(
    etiquetaRepository,
  );
  // Fix: POST /orden-produccion/{op}/pieza/{pieza}/porcentaje-instalacion.
  final enviarAvancePieza = EnviarAvanceInstalacionPiezaUseCase(
    InstalacionPiezaRepositoryImpl(
      InstalacionPiezaRemoteDatasource(authorized: authorized),
      ensureSession,
    ),
  );
  final cargarInstalacion = CargarInstalacionUseCase(instalacionRepository);
  // Fix: pending permite % en local si falla la red tras guardar instalación.
  final guardarInstalacion = GuardarInstalacionUseCase(
    instalacionRepository,
    enviarPorcentaje,
    enviarAvancePieza,
    pending: pendingSyncRepository,
  );
  const installationProgress = ProgresoInstalacionUseCase();
  return InstalarController(
    cargarInstalacion,
    guardarInstalacion,
    // Fix: "Registrar" paso solo en local; "Guardar" envía.
    GuardarInstalacionLocalUseCase(instalacionRepository),
    installationProgress,
    obra: obra,
    porcentajeInicial: porcentajeInicial,
    productionOrder: productionOrder,
    piece: piece,
    // Fix: proceso_instalacion de /piezas (pasos ya subidos).
    remoteStepCodes: remoteStepCodes,
    installationStatus: installationStatus,
  );
}

// Fix: purga instalaciones cerradas (100%, sincronizadas, sin pendientes) con
// más de 7 días — se dispara al entrar al menú, no depende de red. Sufijo
// "Wired" (igual que createInstalarControllerWired) para no chocar con el
// wrapper del mismo nombre en app_composition.dart.
PurgarInstalacionesCompletadasUseCase
createPurgarInstalacionesCompletadasWired() {
  final repository = InstalacionRepositoryImpl(
    InstalacionLocalDatasource(appDatabase),
  );
  return PurgarInstalacionesCompletadasUseCase(
    repository,
    pendingSyncRepository,
  );
}
