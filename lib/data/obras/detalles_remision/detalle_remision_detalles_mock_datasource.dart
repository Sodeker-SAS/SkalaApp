import 'package:skala/domian/entities/detalles_remision/detalles_remision_detalles.dart';

class DetalleRemisionDetallesMockDatasource {
  Future<List<DetallesRemisionDetalles>> fetchDetalleRemisionDetalles() async {
    return [
      DetallesRemisionDetalles(
        op: 123456789012,
        descripcion: 'puerta vitrina con fijo + proyectantes',
        cantidad: 1,
        estado: null,
        cantArticulos: 63,
        noconformidad: null,
        articulos:
            '2 hoja - 5 accesorios - 1 marco fijo - 1 t101 - 42 anclajes - 2 proyectantes - 3 t117 - 4 t263 - 1 aci025 - 1 aci026 - 1 marco puerta',
      ),
      DetallesRemisionDetalles(
        op: 123456789013,
        descripcion: 'puerta vitrina con fijo',
        cantidad: 1,
        noconformidad: 'No conformidad',
        estado: 1,
        cantArticulos: 20,
        articulos:
            '2 hoja - 5 accesorios - 3 marco fijo - 1 t101 - 2 t117 - 8 t263 - 1 aci025 - 1 aci026 - marco puerta',
      ),
      DetallesRemisionDetalles(
        op: 123456789014,
        descripcion: 'puerta vitrina con fijo',
        cantidad: 1,
        cantArticulos: 16,
        noconformidad: null,
        estado: null,
        articulos:
            '2 hoja - 3 marco fijo - 1 t101 - 1 t117 - 6 t263 1 aci025 - 1 aci026 - '
            '1 marco puerta',
      ),
      DetallesRemisionDetalles(
        op: 123456789015,
        descripcion: 'puerta vitrina con fijo + proyectantes',
        cantidad: 1,
        noconformidad: 'No conformidad',
        estado: 2,
        cantArticulos: 25,
        articulos:
            '2 hoja -  1 alfajía - 3 marco fijo -'
            ' 1 t101 - 4 proyectantes - 2 t117 - 8'
            ' t263 - 1 aci025 - 1 aci026 - 1 marco puerta - 1 t143',
      ),
    ];
  }

  Future<DetallesRemisionDetalles?> obtenerPorOp(int op) async {
    final detalles = await fetchDetalleRemisionDetalles();
    for (final detalle in detalles) {
      if (detalle.op == op) return detalle;
    }
    return null;
  }
}
