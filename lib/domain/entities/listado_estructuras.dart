import 'package:skala/core/text/display_text_normalizer.dart';

// Fix: alto/ancho/vidrio/color/ubicacion pasan a opcionales; un artículo real
// de remisión (ver detalle_op_inline_list.dart) hoy no trae esas specs desde
// el backend, pero sí referencia y % de instalación reales. Se pueden agregar
// cuando exista un endpoint con esos datos por artículo.
class ListadoEstructuras {
  final String referencia;
  final double? alto;
  final double? ancho;
  final String? color;
  final String? vidrio;
  final String? ubicacion;
  final double porcentajeInstalacion;
  // Fix: pieza de la OP (ej. 1/3) para el encabezado de /instalar; opcional
  // porque no todos los orígenes la traen (total solo desde /piezas).
  final int? piece;
  final int? totalPieces;

  // Fix: clave del avance local; por pieza (OP-P1) para que las piezas de una
  // misma OP no compartan pasos. Sin pieza se mantiene la OP (legacy).
  String get installationKey =>
      piece == null ? referencia : '$referencia-P$piece';

  const ListadoEstructuras._({
    required this.referencia,
    required this.alto,
    required this.ancho,
    required this.color,
    required this.vidrio,
    required this.ubicacion,
    required this.porcentajeInstalacion,
    this.piece,
    this.totalPieces,
  });

  factory ListadoEstructuras({
    required String referencia,
    double? alto,
    double? ancho,
    String? color,
    String? vidrio,
    String? ubicacion,
    required double porcentajeInstalacion,
    int? piece,
    int? totalPieces,
  }) {
    return ListadoEstructuras._(
      referencia: normalizeDisplayText(referencia),
      alto: alto,
      ancho: ancho,
      color: color == null ? null : normalizeDisplayText(color),
      vidrio: vidrio == null ? null : normalizeDisplayText(vidrio),
      ubicacion: ubicacion == null ? null : normalizeDisplayText(ubicacion),
      porcentajeInstalacion: porcentajeInstalacion,
      piece: piece,
      totalPieces: totalPieces,
    );
  }

  // Fix: listado muestra avance local sin re-normalizar textos ya normalizados.
  ListadoEstructuras copyWith({double? porcentajeInstalacion}) {
    return ListadoEstructuras._(
      referencia: referencia,
      alto: alto,
      ancho: ancho,
      color: color,
      vidrio: vidrio,
      ubicacion: ubicacion,
      porcentajeInstalacion:
          porcentajeInstalacion ?? this.porcentajeInstalacion,
      piece: piece,
      totalPieces: totalPieces,
    );
  }
}
