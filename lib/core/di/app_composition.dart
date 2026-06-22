import 'package:skala/aplication/obras/cargar_obras.dart';
import 'package:skala/aplication/remisiones/cargar_remisiones.dart';
import 'package:skala/data/obras/obra_mock_datasource.dart';
import 'package:skala/data/obras/remision_mock_datasource.dart';
import 'package:skala/data/obras/repositories/remision_repository_impl.dart';
import 'package:skala/presentation/controller/lista_obras_controller.dart';
import 'package:skala/data/obras/repositories/obra_repository_impl.dart';
import 'package:skala/presentation/controller/lista_remision_controller.dart';

ListaObrasController createListaObrasController() {
  final datasource = ObraMockDatasource();
  final repository = ObrasRepositoryImpl(datasource);
  final cargarObras = CargarObrasUseCase(repository);
  return ListaObrasController(cargarObras);
}

ListadoRemisionController createListadoRemisionController() {
  final datasource = RemisionMockDatasource();
  final repository = RemisionRepositoryImpl(datasource);
  final cargarRemisiones = CargarRemisionesUseCase(repository);
  return ListadoRemisionController(cargarRemisiones);
}
