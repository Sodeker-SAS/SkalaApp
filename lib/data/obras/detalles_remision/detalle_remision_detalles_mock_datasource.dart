import 'package:skala/domian/entities/detalles_remision/detalles_remision_detalles.dart';

class DetalleRemisionDetallesMockDatasource {
  Future<List<DetallesRemisionDetalles>> fetchDetalleRemisionDetalles() async {
    return [
      DetallesRemisionDetalles(
        op: 123456789012,
        descripcion: 'puerta vitrina con fijo + proyectantes',
        cantidad: 1,
        cantArticulos: 63,
        articulos:
            '2 hojas - 5 accesorios - 1 marco fijo - 1 t101 - 42 anclajes - 2 proyectantes - 3 t117 - 4 t263 - 1 aci025 - 1 aci026 - 1 marco puerta',
      ),
      DetallesRemisionDetalles(
        op: 123456789013,
        descripcion: 'puerta vitrina con fijo',
        cantidad: 1,
        cantArticulos: 20,
        articulos:
            '2 hojas - 5 accesorios - 3 marco fijo - 1 t101 - 2 t117 - 8 t263 - 1 aci025 - 1 aci026 - marco puerta',
      ),
    ];
  }
}
