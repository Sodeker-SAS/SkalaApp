import 'package:skala/application/remisiones/cargar_remisiones.dart';
import 'package:skala/application/seguimiento/cargar_adjuntos_seguimiento.dart';
import 'package:skala/application/seguimiento/cargar_publicaciones_seguimiento.dart';
import 'package:skala/application/seguimiento/cargar_seguimientos_obra.dart';
import 'package:skala/application/seguimiento/cargar_seguimientos_remision.dart';
import 'package:skala/application/seguimiento/guardar_publicacion_seguimiento.dart';
import 'package:skala/application/seguimiento/purgar_publicaciones_completadas.dart';
import 'package:skala/core/di/core_singletons_composition.dart';
import 'package:skala/core/di/network_composition.dart';
import 'package:skala/core/di/sync_purge_composition.dart';
import 'package:skala/data/seguimiento/datasources/seguimiento_obra_local_datasource.dart';
import 'package:skala/data/seguimiento/datasources/seguimiento_obra_remote_datasource.dart';
import 'package:skala/data/seguimiento/repositories/seguimiento_obra_repository_impl.dart';
import 'package:skala/presentation/controller/seguimiento_controller.dart';

// Fix: listado de seguimientos de la obra desde el backend (con cache local).
final _seguimientoObraRepository = SeguimientoObraRepositoryImpl(
  SeguimientoObraRemoteDatasource(authorized: authorizedRequest),
  SeguimientoObraLocalDatasource(appDatabase),
  offlineModeStore,
  networkStatus,
  ensureRemoteSession,
);

SeguimientoController createSeguimientoController({
  String? codigoRemisionContexto,
  String? consecutivoObra,
}) {
  final remisionRepository = createRemisionRepository();
  final cargarRemisiones = CargarRemisionesUseCase(remisionRepository);
  final cargarPublicaciones = CargarPublicacionesSeguimientoUseCase(
    seguimientoRepository,
  );
  final guardarPublicacion = GuardarPublicacionSeguimientoUseCase(
    seguimientoRepository,
    // Fix: fotos de la cola en archivo (error 3).
    attachmentFiles: pendingAttachmentFiles,
  );
  return SeguimientoController(
    cargarRemisiones: cargarRemisiones,
    cargarPublicaciones: cargarPublicaciones,
    guardarPublicacion: guardarPublicacion,
    cargarSeguimientosObra: CargarSeguimientosObraUseCase(
      _seguimientoObraRepository,
    ),
    cargarSeguimientosRemision: CargarSeguimientosRemisionUseCase(
      _seguimientoObraRepository,
    ),
    cargarAdjuntosSeguimiento: CargarAdjuntosSeguimientoUseCase(
      _seguimientoObraRepository,
    ),
    codigoRemisionContexto: codigoRemisionContexto,
    consecutivoObra: consecutivoObra,
  );
}

// Fix: seguimiento — mismo wrapper que firma/recepción para menu_scope.dart.
PurgarPublicacionesCompletadasUseCase
createPurgarPublicacionesSeguimientoCompletadas() =>
    createPurgarPublicacionesSeguimientoWired(
      sessionStore: authSessionStore,
      ensureSession: ensureRemoteSession,
    );
