import 'package:skala/domian/entities/listado_estructuras.dart';
import 'package:skala/domian/repositories/listado_estructura_repository.dart';

class CargarListasObras {
  CargarListasObras(this._repository);
  final ListadoEstructuraRepository _repository;

  Future<List<ListadoEstructuras>> call() async {
    return _repository.fetchListadoEstructuras();
  }
}
