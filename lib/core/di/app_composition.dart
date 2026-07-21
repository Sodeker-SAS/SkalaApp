import 'package:skala/aplication/auth/cerrar_sesion.dart';
import 'package:skala/aplication/auth/guardar_sesion.dart';
import 'package:skala/aplication/auth/iniciar_sesion.dart';
import 'package:skala/aplication/auth/obtener_sesion_guardada.dart';
import 'package:skala/aplication/detalle_remision/cargar_detalle_remision_general.dart';
import 'package:skala/aplication/detalle_remision/cargar_detalles_remision_detalles.dart';
import 'package:skala/aplication/detalle_remision/validar_firma_remision.dart';
import 'package:skala/aplication/firma/guardar_firma.dart';
import 'package:skala/aplication/firma/obtener_firma.dart';
import 'package:skala/aplication/instalacion/cargar_instalacion.dart';
import 'package:skala/aplication/instalacion/guardar_instalacion.dart';
import 'package:skala/aplication/lista_obras/cargar_listas_obras.dart';
import 'package:skala/aplication/noconformidades/buscar_noconformidad_por_codigo.dart';
import 'package:skala/aplication/noconformidades/cargar_noconformidades.dart';
import 'package:skala/aplication/obras/cargar_obras.dart';
import 'package:skala/aplication/remisiones/cargar_remisiones.dart';
import 'package:skala/aplication/remisiones/contar_remisiones_pendientes.dart';
import 'package:skala/aplication/remisiones/obtener_remision_por_codigo.dart';
import 'package:skala/aplication/seguimiento/cargar_publicaciones_seguimiento.dart';
import 'package:skala/aplication/seguimiento/guardar_publicacion_seguimiento.dart';
import 'package:skala/data/seguimiento/datasources/seguimiento_memory_datasource.dart';
import 'package:skala/data/seguimiento/repositories/seguimiento_repository_impl.dart';
import 'package:skala/data/obras/detalles_remision/detalle_remision_detalles_mock_datasource.dart';
import 'package:skala/data/obras/detalles_remision/detalle_remison_genera_datasource.dart';
import 'package:skala/data/obras/repositories/detalle_remision_general_repository_impl.dart';
import 'package:skala/data/obras/repositories/detalles_remision_detalles_repository_impl.dart';
import 'package:skala/data/auth/datasources/auth_mock_datasource.dart';
import 'package:skala/data/auth/datasources/sesion_local_datasource.dart';
import 'package:skala/data/auth/repositories/auth_repository_impl.dart';
import 'package:skala/data/auth/repositories/sesion_local_repository_impl.dart';
import 'package:skala/data/noconformidades/repositories/noconformidad_repository_impl.dart';
import 'package:skala/data/obras/listados_estructuras_mock_datasource.dart';
import 'package:skala/data/obras/obra_mock_datasource.dart';
import 'package:skala/data/obras/repositories/listados_estructura_repository_impl.dart';
import 'package:skala/data/obras/remision_mock_datasource.dart';
import 'package:skala/data/obras/repositories/remision_repository_impl.dart';
import 'package:skala/data/firma/datasources/firma_local_datasource.dart';
import 'package:skala/data/firma/repositories/firma_repository_impl.dart';
import 'package:skala/domian/entities/tipo_firma_remision.dart';
import 'package:skala/data/instalacion/datasources/instalacion_local_datasource.dart';
import 'package:skala/data/instalacion/repositories/instalacion_repository_impl.dart';
import 'package:skala/presentation/controller/detalles_remision/detalles_remision_detalles_controller.dart';
import 'package:skala/presentation/controller/firma_controller.dart';
import 'package:skala/presentation/controller/instalar_controller.dart';
import 'package:skala/presentation/controller/listado_estructura_controller.dart';
import 'package:skala/presentation/controller/lista_obras_controller.dart';
import 'package:skala/data/obras/repositories/obra_repository_impl.dart';
import 'package:skala/presentation/controller/lista_remision_controller.dart';
import 'package:skala/presentation/controller/login_controller.dart';
import 'package:skala/presentation/controller/detalles_remision_controller.dart';
import 'package:skala/presentation/controller/noconformidades_controller.dart';
import 'package:skala/presentation/controller/scaner_controller.dart';
import 'package:skala/presentation/controller/seguimiento_controller.dart';
import 'package:skala/presentation/controller/sub_menu_controller.dart';

// Refactor: una instancia de remisiones para listado y escáner; antes cada factory creaba su mock.
final _remisionDatasource = RemisionMockDatasource();

// Fix: store compartido para que publicaciones adjuntas a remisiones se vean en el tab Detalles.
final _seguimientoDatasource = SeguimientoMemoryDatasource();
final _seguimientoRepository = SeguimientoRepositoryImpl(
  _seguimientoDatasource,
);

final _sesionLocalDatasource = SesionLocalDatasource();
final _sesionLocalRepository = SesionLocalRepositoryImpl(
  _sesionLocalDatasource,
);

final _instalacionDatasource = InstalacionLocalDatasource();
final _instalacionRepository = InstalacionRepositoryImpl(
  _instalacionDatasource,
);

final _firmaDatasource = FirmaLocalDatasource();
final _firmaRepository = FirmaRepositoryImpl(_firmaDatasource);
SubMenuController createSubMenuController() {
  final repository = _createRemisionRepository();
  final contarPendientes = ContarRemisionesPendientesUseCase(repository);
  return SubMenuController(contarPendientes);
}

RemisionRepositoryImpl _createRemisionRepository() =>
    RemisionRepositoryImpl(_remisionDatasource);

ListadoEstructurasController createListadoEstructurasController() {
  final datasource = ListadosEstructurasMockDatasource();
  final repository = ListadosEstructuraRepositoryImpl(datasource);
  // Fix: inyecta repo de instalación para mostrar el % real en el listado.
  final cargarListado = CargarListasObras(repository, _instalacionRepository);
  return ListadoEstructurasController(cargarListado);
}

ListaObrasController createListaObrasController() {
  final datasource = ObraMockDatasource();
  final repository = ObrasRepositoryImpl(datasource);
  final cargarObras = CargarObrasUseCase(repository);
  return ListaObrasController(cargarObras);
}

ListadoRemisionController createListadoRemisionController() {
  final repository = _createRemisionRepository();
  final cargarRemisiones = CargarRemisionesUseCase(repository);
  return ListadoRemisionController(cargarRemisiones);
}

ScanerController createScanerController() {
  final repository = _createRemisionRepository();
  final obtenerRemision = ObtenerRemisionPorCodigoUseCase(repository);
  return ScanerController(obtenerRemision);
}

LoginController createLoginController() {
  final datasource = AuthMockDatasource();
  final repository = AuthRepositoryImpl(datasource);
  final iniciarSesion = IniciarSesionUseCase(repository);
  final guardarSesion = GuardarSesionUseCase(_sesionLocalRepository);
  return LoginController(iniciarSesion, guardarSesion);
}

CerrarSesionUseCase createCerrarSesionUseCase() =>
    CerrarSesionUseCase(_sesionLocalRepository);

ObtenerSesionGuardadaUseCase createObtenerSesionGuardadaUseCase() =>
    ObtenerSesionGuardadaUseCase(_sesionLocalRepository);

InfoEstucturaController createInfoEstructuraController() {
  final generalDatasource = InfoEstructuraMockDatasource();
  final generalRepository = DetalleRemisionGeneralRepositoryImpl(
    generalDatasource,
  );
  final cargarGeneral = CargarDetalleRemisionGeneral(generalRepository);

  final detallesDatasource = DetalleRemisionDetallesMockDatasource();
  final detallesRepository = DetallesRemisionDetallesRepositoryImpl(
    detallesDatasource,
  );
  final cargarDetalles = CargarDetallesRemisionDetalles(detallesRepository);
  // Fix: lectura de firmas cacheadas (transportado + recibido).
  final obtenerFirma = ObtenerFirmaUseCase(_firmaRepository);

  return InfoEstucturaController(cargarGeneral, cargarDetalles, obtenerFirma);
}

DetallesRemisionDetallesController createDetallesRemisionDetallesController() {
  const validarFirmaRemision = ValidarFirmaRemisionUseCase();
  return DetallesRemisionDetallesController(validarFirmaRemision);
}

// Fix: obra = referencia de estructura; porcentajeInicial hasta que haya guardado local.
InstalarController createInstalarController({
  required String obra,
  double porcentajeInicial = 0,
}) {
  final cargarInstalacion = CargarInstalacionUseCase(_instalacionRepository);
  final guardarInstalacion = GuardarInstalacionUseCase(_instalacionRepository);
  return InstalarController(
    cargarInstalacion,
    guardarInstalacion,
    obra: obra,
    porcentajeInicial: porcentajeInicial,
  );
}

FirmaController createFirmaController({required TipoFirmaRemision tipo}) {
  final guardarFirma = GuardarFirmaUseCase(_firmaRepository);
  return FirmaController(guardarFirma, tipo: tipo);
}

// Fix: Seguimiento carga/guarda publicaciones; codigoRemisionContexto filtra el tab Detalles.
SeguimientoController createSeguimientoController({
  String? codigoRemisionContexto,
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
  );
}

// Fix: NC gira alrededor de detalles remisión; un solo repo + mapper, sin mock NC aparte.
NoconformidadesController createNoconformidadesController() {
  final detallesDatasource = DetalleRemisionDetallesMockDatasource();
  final detallesRepository = DetallesRemisionDetallesRepositoryImpl(
    detallesDatasource,
  );
  final ncRepository = NoconformidadRepositoryImpl(detallesRepository);
  final cargar = CargarNoconformidadesUseCase(ncRepository);
  final buscar = BuscarNoconformidadPorCodigoUseCase(ncRepository);
  // Fix: FAB + usa la misma fuente de OPs que el escaneo (via use case).
  final cargarDetalles = CargarDetallesRemisionDetalles(detallesRepository);

  return NoconformidadesController(cargar, buscar, cargarDetalles);
}
