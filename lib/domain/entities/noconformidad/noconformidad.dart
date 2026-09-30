import 'package:skala/domain/entities/estado_noconformidad.dart';

// Fix: registro de no conformidad; observación/fotos se completan en pantalla de registro.
class Noconformidad {
  const Noconformidad({
    required this.id,
    required this.referencia,
    required this.descripcion,
    required this.detalle,
    required this.estado,
    required this.op,
    this.articulos = '',
    this.observacion = '',
    this.imagenPaths = const [],
    this.syncedAt,
    this.codigoRemision = '',
    this.consecutivoObra = '',
    this.productionOrder = '',
    this.piece = 1,
    this.pieces = const [],
    this.registeredAt,
  });

  final String id;
  final String referencia;
  final String descripcion;
  final String detalle;
  final EstadoNoconformidad estado;
  // Fix: OP alineado a String (orden_produccion / código escaneado).
  final String op;
  final String articulos;
  final String observacion;
  final List<String> imagenPaths;
  final DateTime? syncedAt;
  // Fix: NC por obra y por remisión (como seguimientos); vacíos en las
  // registradas antes de este cambio.
  final String codigoRemision;
  final String consecutivoObra;
  // Fix: orden_produccion de la etiqueta para mostrar en "OP"; `op` sigue
  // siendo codigo_producto (clave interna, distingue piezas de una misma OP).
  final String productionOrder;
  // Fix: POST /novedades/instalacion pide piezas y fecha/hora de la novedad.
  final int piece;
  // Fix: NC desde la observación de recepción agrupa varias piezas de una OP
  // (campo `piezas` del POST); vacío en las registradas desde el escáner.
  final List<int> pieces;
  final DateTime? registeredAt;

  // Fix: NC guardadas antes de este cambio no tienen orden_produccion.
  String get displayOp => productionOrder.isNotEmpty ? productionOrder : op;

  // Fix: filtro del tab (remisión o obra); sin contexto se muestran todas.
  bool perteneceA({String? codigoRemision, String? consecutivoObra}) {
    final remision = codigoRemision?.trim() ?? '';
    if (remision.isNotEmpty) return this.codigoRemision == remision;
    final obra = consecutivoObra?.trim() ?? '';
    if (obra.isNotEmpty) return this.consecutivoObra == obra;
    return true;
  }

  Noconformidad copyWith({
    String? observacion,
    List<String>? imagenPaths,
    EstadoNoconformidad? estado,
    String? codigoRemision,
    String? consecutivoObra,
    DateTime? registeredAt,
  }) {
    return Noconformidad(
      id: id,
      referencia: referencia,
      descripcion: descripcion,
      detalle: detalle,
      estado: estado ?? this.estado,
      op: op,
      articulos: articulos,
      observacion: observacion ?? this.observacion,
      imagenPaths: imagenPaths ?? this.imagenPaths,
      codigoRemision: codigoRemision ?? this.codigoRemision,
      consecutivoObra: consecutivoObra ?? this.consecutivoObra,
      productionOrder: productionOrder,
      piece: piece,
      pieces: pieces,
      registeredAt: registeredAt ?? this.registeredAt,
    );
  }
}
