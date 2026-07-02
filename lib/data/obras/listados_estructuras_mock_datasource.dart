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
        porcentajeInstalacion: 0.0,
      ),
      ListadoEstructuras(
        referencia: 'v-fachada-norte',
        alto: 1.85,
        ancho: 2.10,
        color: 'gris antracita 7016 y cristal laminado',
        vidrio: 'Vidrio 2',
        ubicacion: 'piso 1 a piso 3',
        porcentajeInstalacion: 0.9,
      ),
      ListadoEstructuras(
        referencia: 'v-balconera',
        alto: 1.20,
        ancho: 1.50,
        color: 'blanco brillante 9003 y cristal templado',
        vidrio: 'Vidrio 3',
        ubicacion: 'piso 4 a piso 6',
        porcentajeInstalacion: 0.7,
      ),
      ListadoEstructuras(
        referencia: 'v-puerta-cristal',
        alto: 2.40,
        ancho: 1.10,
        color: 'negro mate 9005 y cristal importado',
        vidrio: 'Vidrio 1',
        ubicacion: 'piso 10',
        porcentajeInstalacion: 0.3,
      ),
      ListadoEstructuras(
        referencia: 'v-ventana-sur',
        alto: 1.50,
        ancho: 1.80,
        color: 'beige arena 1015 y cristal laminado',
        vidrio: 'Vidrio 2',
        ubicacion: 'piso 2 a piso 5',
        porcentajeInstalacion: 1,
      ),
      ListadoEstructuras(
        referencia: 'v-muro-cortina',
        alto: 3.00,
        ancho: 2.50,
        color: 'plata metallic 9006 y cristal importado',
        vidrio: 'Vidrio 4',
        ubicacion: 'piso 6 a piso 12',
        porcentajeInstalacion: 0.4,
      ),
      ListadoEstructuras(
        referencia: 'v-claraboya',
        alto: 0.90,
        ancho: 0.90,
        color: 'blanco brillante 9003 y cristal importado',
        vidrio: 'Vidrio 1',
        ubicacion: 'piso 8',
        porcentajeInstalacion: 0.9,
      ),
      ListadoEstructuras(
        referencia: 'v-pasillo',
        alto: 2.00,
        ancho: 1.20,
        color: 'blanco brillante 9003 y cristal templado',
        vidrio: 'Vidrio 2',
        ubicacion: 'piso 1 a piso 2',
        porcentajeInstalacion: 1,
      ),
    ];
  }
}
