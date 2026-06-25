import 'package:skala/core/text/display_text_normalizer.dart';

class DetallesRemisionDetalles {
  final int op;
  final String descripcion;
  final int cantidad;
  final int cantArticulos;
  final String articulos;

  const DetallesRemisionDetalles._({
    required this.op,
    required this.descripcion,
    required this.cantidad,
    required this.cantArticulos,
    required this.articulos,
  });

  factory DetallesRemisionDetalles({
    required int op,
    required String descripcion,
    required int cantidad,
    required int cantArticulos,
    required String articulos,
  }) {
    return DetallesRemisionDetalles._(
      op: op,
      descripcion: normalizeDisplayText(descripcion),
      cantidad: cantidad,
      cantArticulos: cantArticulos,
      articulos: normalizeDisplayText(articulos),
    );
  }
}
