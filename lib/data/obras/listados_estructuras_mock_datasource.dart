import 'package:skala/domian/entities/listado_estructuras.dart';

class ListadosEstructurasMockDatasource {
  Future<List<ListadoEstructuras>> fetchListadoEstructuras() async {
    return [
      ListadoEstructuras(
        referencia: 'v-instalacion',
        alto: 2.31,
        ancho: 3.37,
        color: 'blanco brillante 9003 y cristal importado',
        vidrio: 'Vidrio 1',
        ubicacion: 'piso 2 a piso 9',
      ),
      ListadoEstructuras(
        referencia: 'Referencia 2',
        alto: 10.0,
        ancho: 10.0,
        color: 'azul brillante 9053 y cristal importado',
        vidrio: 'Vidrio 2',
        ubicacion: 'piso 5 a piso 9',
      ),
    ];
  }
}
