import 'package:skala/core/text/display_text_normalizer.dart';

class DetallesRemisionDetalles {
  // Fix: en Instalar el título usa codigo_producto (mapeado a op).
  final String op;
  final int pieza;
  final String descripcion;
  final int cantidad;
  final int cantArticulos;
  final String articulos;
  final String? noconformidad;
  final int? estado;
  // Fix: % de instalación real de la pieza (API: porcentaje_instalacion, 0-100);
  // permite mostrar el anillo de avance y sembrar InstalarController al navegar.
  final double porcentajeInstalacion;
  // Fix: specs de Instalar desde API (alto/ancho/vidrio/acabado).
  final double? alto;
  final double? ancho;
  final String? vidrio;
  final String? color;
  // Fix: cantidad_recibida del GET; si null, el campo RECIBIDO empieza vacío.
  final int? cantidadRecibida;
  // Fix: codigo_producto de la etiqueta (ej. 603870600006PZA1MARPUE1); `op`
  // es orden_produccion y el POST /recepcion necesita este código.
  final String codigoProducto;

  // Fix: clave de RECIBIDO por pieza (dos piezas de una OP no se pisan) y
  // código que espera el backend; cache viejo sin código cae a `op`.
  String get recepcionKey => codigoProducto.isNotEmpty ? codigoProducto : op;

  const DetallesRemisionDetalles._({
    required this.op,
    required this.pieza,
    required this.descripcion,
    required this.cantidad,
    required this.cantArticulos,
    required this.articulos,
    required this.noconformidad,
    required this.estado,
    required this.porcentajeInstalacion,
    required this.alto,
    required this.ancho,
    required this.vidrio,
    required this.color,
    required this.cantidadRecibida,
    required this.codigoProducto,
  });

  factory DetallesRemisionDetalles({
    required String op,
    required int pieza,
    required String descripcion,
    required int cantidad,
    required int cantArticulos,
    required String articulos,
    required String? noconformidad,
    required int? estado,
    double porcentajeInstalacion = 0,
    double? alto,
    double? ancho,
    String? vidrio,
    String? color,
    int? cantidadRecibida,
    String codigoProducto = '',
  }) {
    return DetallesRemisionDetalles._(
      op: normalizeDisplayText(op),
      pieza: pieza,
      descripcion: normalizeDisplayText(descripcion),
      cantidad: cantidad,
      cantArticulos: cantArticulos,
      articulos: normalizeDisplayText(articulos),
      noconformidad: noconformidad,
      estado: estado,
      porcentajeInstalacion: porcentajeInstalacion,
      alto: alto,
      ancho: ancho,
      vidrio: vidrio == null ? null : normalizeDisplayText(vidrio),
      color: color == null ? null : normalizeDisplayText(color),
      cantidadRecibida: cantidadRecibida,
      codigoProducto: normalizeDisplayText(codigoProducto),
    );
  }
}
