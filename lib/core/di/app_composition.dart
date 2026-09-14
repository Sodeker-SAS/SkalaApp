import 'package:skala/application/auth/cerrar_sesion.dart';
import 'package:skala/application/auth/iniciar_sesion.dart';
import 'package:skala/application/auth/obtener_sesion_guardada.dart';
import 'package:skala/application/auth/restaurar_sesion.dart';
import 'package:skala/application/detalle_remision/cargar_detalle_remision_general.dart';
import 'package:skala/application/instalacion/purgar_instalaciones_completadas.dart';
import 'package:skala/application/detalle_remision/cargar_detalles_remision_detalles.dart';
import 'package:skala/application/detalle_remision/enviar_recepcion_remision.dart';
import 'package:skala/application/detalle_remision/obtener_recepcion_local.dart';
import 'package:skala/application/detalle_remision/purgar_recepciones_completadas.dart';
import 'package:skala/application/detalle_remision/validar_firma_remision.dart';
import 'package:skala/application/seguimiento/purgar_publicaciones_completadas.dart';
import 'package:skala/application/firma/purgar_firmas_completadas.dart';
import 'package:skala/application/firma/enviar_firima_remision.dart';
import 'package:skala/application/firma/guardar_firma.dart';
import 'package:skala/application/firma/obtener_firma.dart';
import 'package:skala/application/lista_obras/cargar_listas_obras.dart';
import 'package:skala/application/noconformidades/buscar_noconformidad_por_codigo.dart';
import 'package:skala/application/noconformidades/cargar_noconformidades.dart';
import 'package:skala/application/noconformidades/guardar_noconformidad.dart';
import 'package:skala/application/obras/cargar_obras.dart';
import 'package:skala/application/remisiones/cargar_remisiones.dart';
import 'package:skala/application/remisiones/contar_remisiones_pendientes.dart';
import 'package:skala/application/remisiones/precargar_detalles_remisiones.dart';
import 'package:skala/application/seguimiento/cargar_publicaciones_seguimiento.dart';
import 'package:skala/application/seguimiento/guardar_publicacion_seguimiento.dart';
import 'package:skala/application/sync/sincronizar_cache_lectura.dart';
import 'package:skala/data/firma/datasources/firma_remote_datasource.dart';
import 'package:skala/data/obras/datasources/obras_remote_datasource.dart';
import 'package:skala/data/obras/datasources/recepcion_remote_datasource.dart';
import 'package:skala/data/obras/datasources/remision_detalle_local_datasource.dart';
import 'package:skala/data/obras/datasources/remisiones_remote_datasource.dart';
import 'package:skala/data/obras/datasources/remision_detalle_remote_datasource.dart';
import 'package:skala/data/obras/detalles_remision/remision_detalle_fetch_cache.dart';
import 'package:skala/data/obras/repositories/recepcion_remision_repository_impl.dart';
import 'package:skala/data/seguimiento/datasources/seguimiento_remote_datasource.dart';
import 'package:skala/data/seguimiento/repositories/seguimiento_repository_impl.dart';
import 'package:skala/data/obras/repositories/detalle_remision_general_repository_impl.dart';
import 'package:skala/data/obras/repositories/detalles_remision_detalles_repository_impl.dart';
import 'package:skala/data/auth/datasources/auth_remote_datasource.dart';
import 'package:skala/data/auth/datasources/sesion_local_datasource.dart';
import 'package:skala/data/auth/etiqueta/datasources/etiqueta_local_datasource.dart';
import 'package:skala/data/auth/etiqueta/datasources/etiqueta_remote_datasource.dart';
import 'package:skala/data/auth/etiqueta/repositories/etiqueta_repository_impl.dart';
import 'package:skala/data/auth/repositories/auth_repository_impl.dart';
import 'package:skala/data/auth/repositories/sesion_local_repository_impl.dart';
import 'package:skala/core/auth/auth_session_store.dart';
import 'package:skala/core/auth/ensure_remote_session.dart';
import 'package:skala/core/di/listado_remisiones_obra_composition.dart';
import 'package:skala/core/di/instalar_composition.dart';
import 'package:skala/core/di/network_composition.dart';
import 'package:skala/core/di/scaner_composition.dart';
import 'package:skala/core/di/sync_purge_composition.dart';
import 'package:skala/data/noconformidades/datasources/noconformidad_local_datasource.dart';
import 'package:skala/data/noconformidades/repositories/noconformidad_repository_impl.dart';
import 'package:skala/data/obras/listados_estructuras_mock_datasource.dart';
import 'package:skala/data/obras/repositories/listados_estructura_repository_impl.dart';
import 'package:skala/data/obras/remision_mock_datasource.dart';
import 'package:skala/data/obras/repositories/remision_repository_impl.dart';
import 'package:skala/data/firma/datasources/firma_local_datasource.dart';
import 'package:skala/data/firma/datasources/firma_sync_local_datasource.dart';
import 'package:skala/data/firma/repositories/firma_repository_impl.dart';
import 'package:skala/domian/entities/tipo_firma_remision.dart';
import 'package:skala/data/instalacion/datasources/instalacion_local_datasource.dart';
import 'package:skala/data/instalacion/repositories/instalacion_repository_impl.dart';
import 'package:skala/presentation/controller/detalles_remision_detalles_controller.dart';
import 'package:skala/presentation/controller/firma_controller.dart';
import 'package:skala/presentation/controller/instalar_controller.dart';
import 'package:skala/presentation/controller/listado_estructura_controller.dart';
import 'package:skala/presentation/controller/listado_remisiones_obra_controller.dart';
import 'package:skala/presentation/controller/lista_obras_controller.dart';
import 'package:skala/data/obras/repositories/obra_repository_impl.dart';
import 'package:skala/presentation/controller/lista_remision_controller.dart';
import 'package:skala/presentation/controller/login_controller.dart';
import 'package:skala/presentation/controller/detalles_remision_controller.dart';
import 'package:skala/presentation/controller/noconformidades_controller.dart';
import 'package:skala/presentation/controller/scaner_controller.dart';
import 'package:skala/presentation/controller/seguimiento_controller.dart';
import 'package:skala/presentation/controller/sub_menu_controller.dart';
import 'package:skala/data/local/app_database.dart';
import 'package:skala/data/obras/datasources/obras_local_datasource.dart';
import 'package:skala/data/obras/datasources/remisiones_local_datasource.dart';

final _appDatabase = AppDatabase();

// Fix: red/cola viven en network_composition; aquí solo se reutilizan.
final _offlineModeStore = offlineModeStore;
final _networkStatus = networkStatus;

final _remisionesLocalDatasource = RemisionesLocalDatasource(_appDatabase);

final _seguimientoRemoteDatasource = SeguimientoRemoteDatasource(
  sessionStore: _authSessionStore,
);

final _seguimientoRepository = SeguimientoRepositoryImpl(
  seguimientoLocalDatasource,
  _seguimientoRemoteDatasource,
);

final _sesionLocalDatasource = SesionLocalDatasource();
final _sesionLocalRepository = SesionLocalRepositoryImpl(
  _sesionLocalDatasource,
);

final _authSessionStore = AuthSessionStore();
final _authRemoteDatasource = AuthRemoteDatasource();
final _authRepository = AuthRepositoryImpl(
  _authRemoteDatasource,
  _sesionLocalRepository,
  _authSessionStore,
);

// Fix: renovar token vencido con red antes de GET (no tratar sesión como offline).
final _ensureRemoteSession = EnsureRemoteSession(
  _authRepository,
  _authSessionStore,
);

final _instalacionDatasource = InstalacionLocalDatasource();
final _instalacionRepository = InstalacionRepositoryImpl(
  _instalacionDatasource,
);

final _firmaDatasource = FirmaLocalDatasource();

final _remisionesRemoteDatasource = RemisionesRemoteDatasource(
  sessionStore: _authSessionStore,
);

final _firmaRemoteDatasource = FirmaRemoteDatasource(
  sessionStore: _authSessionStore,
);

// Fix: auditoría 2026-09-11 (P1) — faltaba syncLocal; enviarFirmaRemision
// nunca registraba "firma enviada" y listarFirmasGuardadas() siempre
// devolvía [], así que PurgarFirmasCompletadasUseCase no tenía qué purgar.
final _firmaSyncLocalDatasource = FirmaSyncLocalDatasource();
final _firmaRepository = FirmaRepositoryImpl(
  _firmaDatasource,
  _firmaRemoteDatasource,
  syncLocal: _firmaSyncLocalDatasource,
);

final _remisionMockDatasource = RemisionMockDatasource();

final _remisionDetalleRemoteDatasource = RemisionDetalleRemoteDatasource(
  sessionStore: _authSessionStore,
);

// Fix: local durable para recepción offline (antes el repo no tenía datasource).
final _recepcionRemisionRepository = RecepcionRemisionRepositoryImpl(
  RecepcionRemoteDatasource(sessionStore: _authSessionStore),
  local: recepcionLocalDatasource,
  network: _networkStatus,
  pending: pendingSyncRepository,
);

final _remisionDetalleLocalDatasource = RemisionDetalleLocalDatasource(
  _appDatabase,
);

final _remisionDetalleFetchCache = RemisionDetalleFetchCache(
  _remisionDetalleRemoteDatasource,
  _remisionDetalleLocalDatasource,
  _offlineModeStore,
  _networkStatus,
  _ensureRemoteSession,
);
SubMenuController createSubMenuController() {
  final repository = _createRemisionRepository();
  final contarPendientes = ContarRemisionesPendientesUseCase(repository);
  return SubMenuController(contarPendientes);
}

RemisionRepositoryImpl _createRemisionRepository() => RemisionRepositoryImpl(
  _remisionesRemoteDatasource,
  _remisionesLocalDatasource,
  _remisionMockDatasource,
  _offlineModeStore,
  _networkStatus,
  _ensureRemoteSession,
);
ListadoEstructurasController createListadoEstructurasController() {
  final datasource = ListadosEstructurasMockDatasource();
  final repository = ListadosEstructuraRepositoryImpl(datasource);
  final cargarListado = CargarListasObras(repository, _instalacionRepository);
  return ListadoEstructurasController(cargarListado);
}

ListadoRemisionesObraController createListadoRemisionesObraController() {
  return createListadoRemisionesObraControllerWired(
    repository: _createRemisionRepository(),
    detalleFetchCache: _remisionDetalleFetchCache,
  );
}

ListaObrasController createListaObrasController() {
  final remote = ObrasRemoteDatasource(sessionStore: _authSessionStore);
  final local = ObrasLocalDatasource(_appDatabase);
  final repository = ObrasRepositoryImpl(
    remote,
    local,
    _offlineModeStore,
    _networkStatus,
    _ensureRemoteSession,
  );
  final cargarObras = CargarObrasUseCase(repository);
  return ListaObrasController(cargarObras);
}

ListadoRemisionController createListadoRemisionController() {
  final repository = _createRemisionRepository();
  final cargarRemisiones = CargarRemisionesUseCase(repository);
  final detalleRepo = DetalleRemisionGeneralRepositoryImpl(
    _remisionDetalleFetchCache,
  );
  // Fix: precarga suave al listar; skip si ya hay SQLite + delay 2s (protege API).
  final precargarDetalles = PrecargarDetallesRemisionesUseCase(
    detalleRepo,
    _networkStatus,
  );
  return ListadoRemisionController(cargarRemisiones, precargarDetalles);
}

ScanerController createScanerController() {
  // Fix: escáner busca etiqueta API (ya no remisión mock por código).
  return createScanerControllerWired(
    sessionStore: _authSessionStore,
    ensureSession: _ensureRemoteSession,
    database: _appDatabase,
  );
}

LoginController createLoginController() {
  // Fix: datasource remoto + reutilizar token vigente vía sesión guardada.
  final iniciarSesion = IniciarSesionUseCase(_authRepository);
  final obtenerSesion = ObtenerSesionGuardadaUseCase(_sesionLocalRepository);
  return LoginController(iniciarSesion, obtenerSesion, _authSessionStore);
}

CerrarSesionUseCase createCerrarSesionUseCase() =>
    CerrarSesionUseCase(_authRepository);

RestaurarSesionUseCase createRestaurarSesionUseCase() =>
    RestaurarSesionUseCase(_authRepository);

InfoEstucturaController createInfoEstructuraController() {
  // Fix: detalle real vía remote + cache (ya no mocks InfoEstructura/Detalles).
  final generalRepository = DetalleRemisionGeneralRepositoryImpl(
    _remisionDetalleFetchCache,
  );
  final cargarGeneral = CargarDetalleRemisionGeneral(generalRepository);

  final detallesRepository = DetallesRemisionDetallesRepositoryImpl(
    _remisionDetalleFetchCache,
  );
  final cargarDetalles = CargarDetallesRemisionDetalles(detallesRepository);
  // Fix: lectura de firmas cacheadas (transportado + recibido).
  final obtenerFirma = ObtenerFirmaUseCase(_firmaRepository);

  return InfoEstucturaController(cargarGeneral, cargarDetalles, obtenerFirma);
}

DetallesRemisionDetallesController createDetallesRemisionDetallesController() {
  const validarFirmaRemision = ValidarFirmaRemisionUseCase();
  // Fix: enviar + leer local para lock offline de RECIBIDO.
  final enviarRecepcion = EnviarRecepcionRemisionUseCase(
    _recepcionRemisionRepository,
  );
  final obtenerRecepcionLocal = ObtenerRecepcionLocalUseCase(
    _recepcionRemisionRepository,
  );
  return DetallesRemisionDetallesController(
    validarFirmaRemision,
    enviarRecepcion,
    obtenerRecepcionLocal,
  );
}

// Fix: obra = referencia (codigo_producto); envío % vía instalar_composition + API.
InstalarController createInstalarController({
  required String obra,
  double porcentajeInicial = 0,
}) {
  return createInstalarControllerWired(
    instalacionRepository: _instalacionRepository,
    sessionStore: _authSessionStore,
    ensureSession: _ensureRemoteSession,
    obra: obra,
    porcentajeInicial: porcentajeInicial,
  );
}

// Fix: purga instalaciones cerradas hace 7+ días; wrapper para mantener a
// presentation importando solo app_composition (patrón del resto del DI).
PurgarInstalacionesCompletadasUseCase createPurgarInstalacionesCompletadas() =>
    createPurgarInstalacionesCompletadasWired();

// Fix: auditoría 2026-09-11 (P1) — mismos wrappers que instalación pero para
// firma/recepción, antes inexistentes (ver sync_purge_composition.dart).
PurgarFirmasCompletadasUseCase createPurgarFirmasCompletadas() =>
    createPurgarFirmasCompletadasWired(sessionStore: _authSessionStore);

PurgarRecepcionesCompletadasUseCase createPurgarRecepcionesCompletadas() =>
    createPurgarRecepcionesCompletadasWired(sessionStore: _authSessionStore);

// Fix: seguimiento — mismo wrapper que firma/recepción para menu_scope.dart.
PurgarPublicacionesCompletadasUseCase
createPurgarPublicacionesSeguimientoCompletadas() =>
    createPurgarPublicacionesSeguimientoWired(sessionStore: _authSessionStore);

FirmaController createFirmaController({
  required TipoFirmaRemision tipo,
  required String codigoRemision,
}) {
  final guardarFirma = GuardarFirmaUseCase(_firmaRepository);
  // Fix: P1-2 auditoría — sin red, la firma queda en la cola local (igual que instalación).
  final enviarFirmaRemision = EnviarFirimaRemision(
    _firmaRepository,
    pending: pendingSyncRepository,
  );
  return FirmaController(
    guardarFirma,
    enviarFirmaRemision,
    tipo: tipo,
    codigoRemision: codigoRemision,
  );
}

// Fix: Seguimiento carga/guarda publicaciones; codigoRemisionContexto filtra el tab Detalles.
SeguimientoController createSeguimientoController({
  String? codigoRemisionContexto,
  String? consecutivoObra,
}) {
  final remisionRepository = _createRemisionRepository();
  final cargarRemisiones = CargarRemisionesUseCase(remisionRepository);
  final cargarPublicaciones = CargarPublicacionesSeguimientoUseCase(
    _seguimientoRepository,
  );
  final guardarPublicacion = GuardarPublicacionSeguimientoUseCase(
    _seguimientoRepository,
  );
  return SeguimientoController(
    cargarRemisiones: cargarRemisiones,
    cargarPublicaciones: cargarPublicaciones,
    guardarPublicacion: guardarPublicacion,
    codigoRemisionContexto: codigoRemisionContexto,
    consecutivoObra: consecutivoObra,
  );
}

NoconformidadesController createNoconformidadesController({
  String? codigoRemision,
  String? consecutivoObra,
}) {
  final detallesRepository = DetallesRemisionDetallesRepositoryImpl(
    _remisionDetalleFetchCache,
  );
  final etiquetaRemote = EtiquetaRemoteDatasource(
    sessionStore: _authSessionStore,
  );
  // Fix: NC reutiliza el mismo cache SQLite de etiqueta que el escáner.
  final etiquetaRepository = EtiquetaRepositoryImpl(
    etiquetaRemote,
    _ensureRemoteSession,
    local: EtiquetaLocalDatasource(_appDatabase),
    offline: _offlineModeStore,
    network: _networkStatus,
  );
  final ncLocal = NoconformidadLocalDatasource();
  final ncRepository = NoconformidadRepositoryImpl(etiquetaRepository, ncLocal);
  final cargar = CargarNoconformidadesUseCase(ncRepository);
  final buscar = BuscarNoconformidadPorCodigoUseCase(ncRepository);
  final cargarDetalles = CargarDetallesRemisionDetalles(detallesRepository);
  final cargarRemisiones = CargarRemisionesUseCase(_createRemisionRepository());
  final guardar = GuardarNoconformidadUseCase(ncRepository);

  return NoconformidadesController(
    cargar,
    buscar,
    cargarDetalles,
    cargarRemisiones,
    guardar,
    codigoRemision: codigoRemision,
    consecutivoObra: consecutivoObra,
  );
}

SincronizarCacheLectura createSincronizarCacheLectura() {
  final obrasRemote = ObrasRemoteDatasource(sessionStore: _authSessionStore);
  final obrasLocal = ObrasLocalDatasource(_appDatabase);
  final obrasRepo = ObrasRepositoryImpl(
    obrasRemote,
    obrasLocal,
    _offlineModeStore,
    _networkStatus,
    _ensureRemoteSession,
  );
  // Fix: menú solo sync obras; remisiones/detalle al abrir listado (protege API).
  return SincronizarCacheLectura(
    obras: obrasRepo,
    network: _networkStatus,
    ensureSession: _ensureRemoteSession,
  );
}

// Fix: arranque del monitor + flush; app_go no toca AuthSessionStore directo.
Future<void> startAppConnectivity() {
  return startConnectivityMonitoring(
    sessionStore: _authSessionStore,
    ensureSession: _ensureRemoteSession,
  );
}
