import 'package:skala/application/lista_obras/cargar_listas_obras.dart';
import 'package:skala/application/obras/cargar_obras.dart';
import 'package:skala/application/remisiones/cargar_remisiones.dart';
import 'package:skala/application/remisiones/cargar_remisiones_por_conductor.dart';
import 'package:skala/application/remisiones/contar_remisiones_pendientes.dart';
import 'package:skala/application/remisiones/precargar_detalles_remisiones.dart';
import 'package:skala/core/di/core_singletons_composition.dart';
import 'package:skala/core/di/listado_remisiones_obra_composition.dart';
import 'package:skala/core/di/network_composition.dart';
import 'package:skala/data/obras/datasources/obras_local_datasource.dart';
import 'package:skala/data/obras/datasources/obras_remote_datasource.dart';
import 'package:skala/data/obras/listados_estructuras_mock_datasource.dart';
import 'package:skala/data/obras/repositories/detalle_remision_general_repository_impl.dart';
import 'package:skala/data/obras/repositories/listados_estructura_repository_impl.dart';
import 'package:skala/data/obras/repositories/obra_repository_impl.dart';
import 'package:skala/presentation/controller/listado_estructura_controller.dart';
import 'package:skala/presentation/controller/listado_remisiones_obra_controller.dart';
import 'package:skala/presentation/controller/lista_obras_controller.dart';
import 'package:skala/presentation/controller/lista_remision_controller.dart';
import 'package:skala/presentation/controller/sub_menu_controller.dart';

SubMenuController createSubMenuController() {
  final repository = createRemisionRepository();
  final contarPendientes = ContarRemisionesPendientesUseCase(repository);
  return SubMenuController(contarPendientes);
}

ListadoEstructurasController createListadoEstructurasController() {
  final datasource = ListadosEstructurasMockDatasource();
  final repository = ListadosEstructuraRepositoryImpl(datasource);
  final cargarListado = CargarListasObras(repository, instalacionRepository);
  return ListadoEstructurasController(cargarListado);
}

ListadoRemisionesObraController createListadoRemisionesObraController() {
  return createListadoRemisionesObraControllerWired(
    repository: createRemisionRepository(),
    detalleFetchCache: remisionDetalleFetchCache,
  );
}

ListaObrasController createListaObrasController() {
  final remote = ObrasRemoteDatasource(sessionStore: authSessionStore);
  final local = ObrasLocalDatasource(appDatabase);
  final repository = ObrasRepositoryImpl(
    remote,
    local,
    offlineModeStore,
    networkStatus,
    ensureRemoteSession,
  );
  final cargarObras = CargarObrasUseCase(repository);
  final contarPendientes = ContarRemisionesPendientesUseCase(
    createRemisionRepository(),
  );
  return ListaObrasController(cargarObras, contarPendientes);
}

ListadoRemisionController createListadoRemisionController() {
  final repository = createRemisionRepository();
  final cargarRemisiones = CargarRemisionesUseCase(repository);
  final cargarRemisionesPorConductor = CargarRemisionesPorConductorUseCase(
    repository,
  );
  final detalleRepo = DetalleRemisionGeneralRepositoryImpl(
    remisionDetalleFetchCache,
  );
  // Fix: precarga suave al listar; skip si ya hay SQLite + delay 2s (protege API).
  final precargarDetalles = PrecargarDetallesRemisionesUseCase(
    detalleRepo,
    networkStatus,
  );
  return ListadoRemisionController(
    cargarRemisiones,
    precargarDetalles,
    cargarRemisionesPorConductor: cargarRemisionesPorConductor,
  );
}
