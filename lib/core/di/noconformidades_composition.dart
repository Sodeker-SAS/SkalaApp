import 'package:skala/application/detalle_remision/cargar_detalles_remision_detalles.dart';
import 'package:skala/application/noconformidades/buscar_noconformidad_por_codigo.dart';
import 'package:skala/application/noconformidades/cargar_adjuntos_novedad.dart';
import 'package:skala/application/noconformidades/cargar_noconformidades.dart';
import 'package:skala/application/noconformidades/cargar_novedades_instalacion.dart';
import 'package:skala/application/noconformidades/enviar_noconformidad.dart';
import 'package:skala/application/noconformidades/enviar_noconformidad_recepcion.dart';
import 'package:skala/application/noconformidades/purgar_noconformidades_completadas.dart';
import 'package:skala/application/remisiones/cargar_remisiones.dart';
import 'package:skala/core/di/core_singletons_composition.dart';
import 'package:skala/core/di/network_composition.dart';
import 'package:skala/core/di/noconformidades_signal_composition.dart';
import 'package:skala/data/auth/etiqueta/datasources/etiqueta_local_datasource.dart';
import 'package:skala/data/auth/etiqueta/datasources/etiqueta_remote_datasource.dart';
import 'package:skala/data/auth/etiqueta/repositories/etiqueta_repository_impl.dart';
import 'package:skala/data/noconformidades/datasources/noconformidad_local_datasource.dart';
import 'package:skala/data/noconformidades/datasources/noconformidad_remote_datasource.dart';
import 'package:skala/data/noconformidades/datasources/novedad_instalacion_local_datasource.dart';
import 'package:skala/data/noconformidades/datasources/novedad_instalacion_remote_datasource.dart';
import 'package:skala/data/noconformidades/repositories/noconformidad_repository_impl.dart';
import 'package:skala/data/noconformidades/repositories/novedad_instalacion_repository_impl.dart';
import 'package:skala/data/obras/repositories/detalles_remision_detalles_repository_impl.dart';
import 'package:skala/domain/repositories/noconformidad_repository.dart';
import 'package:skala/presentation/controller/noconformidades_controller.dart';
import 'package:skala/presentation/controller/novedades_instalacion_controller.dart';

// Refactor: auditoría 2026-09-25 (P2-1) — cableado de NC compartido entre
// controller y purga.
NoconformidadRepository _buildNoconformidadRepository() {
  final etiquetaRemote = EtiquetaRemoteDatasource(
    authorized: authorizedRequest,
  );
  // Fix: NC reutiliza el mismo cache SQLite de etiqueta que el escáner.
  final etiquetaRepository = EtiquetaRepositoryImpl(
    etiquetaRemote,
    ensureRemoteSession,
    local: EtiquetaLocalDatasource(appDatabase),
    offline: offlineModeStore,
    network: networkStatus,
  );
  return NoconformidadRepositoryImpl(
    etiquetaRepository,
    NoconformidadLocalDatasource(appDatabase),
    NoconformidadRemoteDatasource(authorized: authorizedRequest),
  );
}

NoconformidadesController createNoconformidadesController({
  String? codigoRemision,
  String? consecutivoObra,
}) {
  final detallesRepository = DetallesRemisionDetallesRepositoryImpl(
    remisionDetalleFetchCache,
  );
  final ncRepository = _buildNoconformidadRepository();
  final cargar = CargarNoconformidadesUseCase(ncRepository);
  final buscar = BuscarNoconformidadPorCodigoUseCase(ncRepository);
  final cargarDetalles = CargarDetallesRemisionDetalles(detallesRepository);
  final cargarRemisiones = CargarRemisionesUseCase(createRemisionRepository());
  // Fix: envía al backend; sin red/sesión encola (se reenvía sola).
  final enviar = EnviarNoconformidadUseCase(
    ncRepository,
    pending: pendingSyncRepository,
    changes: noconformidadesChangeSignal,
    attachmentFiles: pendingAttachmentFiles,
  );

  return NoconformidadesController(
    cargar,
    buscar,
    cargarDetalles,
    cargarRemisiones,
    enviar,
    codigoRemision: codigoRemision,
    consecutivoObra: consecutivoObra,
  );
}

// Fix: listado de NC del backend por remisión (tab de la remisión o de la obra).
NovedadesInstalacionController createNovedadesInstalacionController({
  String? codigoRemision,
  String? consecutivoObra,
}) {
  // Fix: con cache SQLite para ver las NC del backend sin red.
  final repository = NovedadInstalacionRepositoryImpl(
    NovedadInstalacionRemoteDatasource(authorized: authorizedRequest),
    local: NovedadInstalacionLocalDatasource(appDatabase),
  );
  // Fix: ya no carga detalles/OP; el backend filtra por codigo_remision.
  return NovedadesInstalacionController(
    CargarNovedadesInstalacionUseCase(
      repository,
      CargarRemisionesUseCase(createRemisionRepository()),
    ),
    CargarAdjuntosNovedadUseCase(repository),
    codigoRemision: codigoRemision,
    consecutivoObra: consecutivoObra,
  );
}

// Fix: auditoría 2026-09-25 (P2-1) — la purga de NC existía sin cablear;
// las NC resueltas y sincronizadas se acumulaban en SQLite.
PurgarNoconformidadesCompletadasUseCase
createPurgarNoconformidadesCompletadas() =>
    PurgarNoconformidadesCompletadasUseCase(
      _buildNoconformidadRepository(),
      pendingSyncRepository,
    );

// Fix: NC desde la observación de recepción (piezas con RECIBIDO distinto);
// mismo envío con cola offline que las NC del escáner.
EnviarNoconformidadRecepcionUseCase createEnviarNoconformidadRecepcion() {
  final repository = _buildNoconformidadRepository();
  return EnviarNoconformidadRecepcionUseCase(
    repository,
    EnviarNoconformidadUseCase(
      repository,
      pending: pendingSyncRepository,
      changes: noconformidadesChangeSignal,
      attachmentFiles: pendingAttachmentFiles,
    ),
  );
}

// Fix: las listas de NC abiertas recargan al cambiar una NC (envío/flush).
Stream<void> noconformidadesChanges() => noconformidadesChangeSignal.changes;
