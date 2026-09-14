import 'package:skala/domain/entities/listado_estructuras.dart';

abstract class ListadoEstructuraRepository {
  Future<List<ListadoEstructuras>> fetchListadoEstructuras();
}
