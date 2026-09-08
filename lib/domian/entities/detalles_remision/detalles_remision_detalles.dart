import 'package:skala/core/text/display_text_normalizer.dart';

class DetallesRemisionDetalles {
  // Fix: OP es String (orden_produccion del API), no int.
  final String op;
  final String descripcion;
  final int cantidad;
  final int cantArticulos;
  final String articulos;
  final String? noconformidad;
  final int? estado;

  const DetallesRemisionDetalles._({
    required this.op,
    required this.descripcion,
    required this.cantidad,
    required this.cantArticulos,
    required this.articulos,
    required this.noconformidad,
    required this.estado,
  });

  factory DetallesRemisionDetalles({
    required String op,
    required String descripcion,
    required int cantidad,
    required int cantArticulos,
    required String articulos,
    required String? noconformidad,
    required int? estado,
  }) {
    return DetallesRemisionDetalles._(
      op: normalizeDisplayText(op),
      descripcion: normalizeDisplayText(descripcion),
      cantidad: cantidad,
      cantArticulos: cantArticulos,
      articulos: normalizeDisplayText(articulos),
      noconformidad: noconformidad,
      estado: estado,
    );
  }
}
