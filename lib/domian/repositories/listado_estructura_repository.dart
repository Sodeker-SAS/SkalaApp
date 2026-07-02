import 'package:skala/domian/entities/listado_estructuras.dart';

abstract class ListadoEstructuraRepository {
  Future<List<ListadoEstructuras>> fetchListadoEstructuras();
}