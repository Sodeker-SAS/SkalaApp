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

  Noconformidad copyWith({
    String? observacion,
    List<String>? imagenPaths,
    EstadoNoconformidad? estado,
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
    );
  }
}
