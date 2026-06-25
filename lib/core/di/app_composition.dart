import 'package:skala/aplication/auth/cerrar_sesion.dart';
import 'package:skala/aplication/auth/guardar_sesion.dart';
import 'package:skala/aplication/auth/iniciar_sesion.dart';
import 'package:skala/aplication/auth/obtener_sesion_guardada.dart';
import 'package:skala/aplication/detalle_remision/cargar_detalle_remision_general.dart';
import 'package:skala/aplication/detalle_remision/cargar_detalles_remision_detalles.dart';
import 'package:skala/aplication/obras/cargar_obras.dart';
import 'package:skala/aplication/remisiones/cargar_remisiones.dart';
import 'package:skala/aplication/remisiones/obtener_remision_por_codigo.dart';
import 'package:skala/data/obras/detalles_remision/detalle_remision_detalles_mock_datasource.dart';
import 'package:skala/data/obras/detalles_remision/detalle_remison_genera_datasource.dart';
import 'package:skala/data/obras/repositories/detalle_remision_general_repository_impl.dart';
import 'package:skala/data/obras/repositories/detalles_remision_detalles_repository_impl.dart';
import 'package:skala/data/auth/datasources/auth_mock_datasource.dart';
import 'package:skala/data/auth/datasources/sesion_local_datasource.dart';
import 'package:skala/data/auth/repositories/auth_repository_impl.dart';
import 'package:skala/data/auth/repositories/sesion_local_repository_impl.dart';
import 'package:skala/data/obras/obra_mock_datasource.dart';
import 'package:skala/data/obras/remision_mock_datasource.dart';
import 'package:skala/data/obras/repositories/remision_repository_impl.dart';
import 'package:skala/presentation/controller/lista_obras_controller.dart';
import 'package:skala/data/obras/repositories/obra_repository_impl.dart';
import 'package:skala/presentation/controller/lista_remision_controller.dart';
import 'package:skala/presentation/controller/login_controller.dart';
import 'package:skala/presentation/controller/detalles_remision_controller.dart';
import 'package:skala/presentation/controller/scaner_controller.dart';

// Refactor: una instancia de remisiones para listado y escáner; antes cada factory creaba su mock.
final _remisionDatasource = RemisionMockDatasource();

final _sesionLocalDatasource = SesionLocalDatasource();
final _sesionLocalRepository = SesionLocalRepositoryImpl(_sesionLocalDatasource);

RemisionRepositoryImpl _createRemisionRepository() =>
    RemisionRepositoryImpl(_remisionDatasource);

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
  final generalRepository =
      DetalleRemisionGeneralRepositoryImpl(generalDatasource);
  final cargarGeneral = CargarDetalleRemisionGeneral(generalRepository);

  final detallesDatasource = DetalleRemisionDetallesMockDatasource();
  final detallesRepository =
      DetallesRemisionDetallesRepositoryImpl(detallesDatasource);
  final cargarDetalles = CargarDetallesRemisionDetalles(detallesRepository);

  return InfoEstucturaController(cargarGeneral, cargarDetalles);
}
