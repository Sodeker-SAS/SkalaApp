import 'package:skala/core/text/display_text_normalizer.dart';

class DetallesRemisionDetalles {
  final int op;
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
    required int op,
    required String descripcion,
    required int cantidad,
    required int cantArticulos,
    required String articulos,
    required String? noconformidad,
    required int? estado,
  }) {
    return DetallesRemisionDetalles._(
      op: op,
      descripcion: normalizeDisplayText(descripcion),
      cantidad: cantidad,
      cantArticulos: cantArticulos,
      articulos: normalizeDisplayText(articulos),
      noconformidad: noconformidad,
      estado: estado,
    );
  }
}
