import 'package:skala/aplication/obras/cargar_obras.dart';
import 'package:skala/data/obras/obra_mock_datasource.dart';
import 'package:skala/presentation/controller/lista_obras_controller.dart';
import 'package:skala/data/obras/repositories/obra_repository_impl.dart';

ListaObrasController createListaObrasController() {
  final datasource = ObraMockDatasource();
  final repository = ObrasRepositoryImpl(datasource);
  final cargarObras = CargarObrasUseCase(repository);
  return ListaObrasController(cargarObras);
}
