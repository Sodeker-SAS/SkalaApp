import 'package:skala/application/obras/buscar_obra_por_codigo.dart';
import 'package:skala/application/obras/cargar_obras.dart';
import 'package:skala/application/remisiones/buscar_remision_por_codigo.dart';
import 'package:skala/application/remisiones/cargar_remisiones.dart';
import 'package:skala/application/remisiones/cargar_remisiones_por_conductor.dart';
import 'package:skala/application/remisiones/contar_remisiones_pendientes.dart';
import 'package:skala/application/remisiones/precargar_detalles_remisiones.dart';
import 'package:skala/core/di/core_singletons_composition.dart';
import 'package:skala/core/di/listado_remisiones_obra_composition.dart';
import 'package:skala/core/di/network_composition.dart';
import 'package:skala/data/obras/datasources/obras_local_datasource.dart';
import 'package:skala/data/obras/datasources/obras_remote_datasource.dart';
import 'package:skala/data/obras/repositories/detalle_remision_general_repository_impl.dart';
import 'package:skala/data/obras/repositories/obra_repository_impl.dart';
import 'package:skala/presentation/controller/listado_remisiones_obra_controller.dart';
import 'package:skala/presentation/controller/lista_obras_controller.dart';
import 'package:skala/presentation/controller/lista_remision_controller.dart';
import 'package:skala/presentation/controller/sub_menu_controller.dart';

SubMenuController createSubMenuController() {
  final repository = createRemisionRepository();
  final contarPendientes = ContarRemisionesPendientesUseCase(repository);
  return SubMenuController(contarPendientes);
}

ListadoRemisionesObraController createListadoRemisionesObraController() {
  return createListadoRemisionesObraControllerWired(
    repository: createRemisionRepository(),
    detalleFetchCache: remisionDetalleFetchCache,
  );
}

ObrasRepositoryImpl _createObrasRepository() => ObrasRepositoryImpl(
  ObrasRemoteDatasource(authorized: authorizedRequest),
  ObrasLocalDatasource(appDatabase),
  offlineModeStore,
  networkStatus,
  ensureRemoteSession,
);

ListaObrasController createListaObrasController() {
  final cargarObras = CargarObrasUseCase(_createObrasRepository());
  return ListaObrasController(cargarObras);
}

// Fix: abrir remisión desde notificación con obra y fecha reales.
BuscarRemisionPorCodigoUseCase createBuscarRemisionPorCodigoUseCase() =>
    BuscarRemisionPorCodigoUseCase(
      detalle: DetalleRemisionGeneralRepositoryImpl(remisionDetalleFetchCache),
      obras: _createObrasRepository(),
      remisiones: createRemisionRepository(),
    );

// Fix: obra de la pieza escaneada (cache) para reconstruir la navegación.
BuscarObraPorCodigoUseCase createBuscarObraPorCodigoUseCase() =>
    BuscarObraPorCodigoUseCase(_createObrasRepository());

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
