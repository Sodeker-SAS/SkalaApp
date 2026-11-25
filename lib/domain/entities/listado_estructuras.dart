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
  // Fix: referencia de la estructura (ej. V1); distinta de `referencia`, que
  // es la OP y la clave del avance local.
  final String? structureReference;
  // Fix: cantidad de unidades de la estructura; null = no se conoce.
  final int? quantity;
  final String? ubicacion;
  final double porcentajeInstalacion;
  // Fix: pieza de la OP (ej. 1/3) para el encabezado de /instalar; opcional
  // porque no todos los orígenes la traen (total solo desde /piezas).
  final int? piece;
  final int? totalPieces;
  // Fix: proceso_instalacion de /piezas (pasos ya subidos); vacío si el
  // origen no lo trae.
  final List<String> installationSteps;
  // Fix: estado_instalacion de /piezas (1 = instalada); null si el origen no
  // lo trae.
  final int? installationStatus;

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
    this.structureReference,
    this.quantity,
    required this.ubicacion,
    required this.porcentajeInstalacion,
    this.piece,
    this.totalPieces,
    this.installationSteps = const [],
    this.installationStatus,
  });

  factory ListadoEstructuras({
    required String referencia,
    double? alto,
    double? ancho,
    String? color,
    String? vidrio,
    String? structureReference,
    int? quantity,
    String? ubicacion,
    required double porcentajeInstalacion,
    int? piece,
    int? totalPieces,
    List<String> installationSteps = const [],
    int? installationStatus,
  }) {
    return ListadoEstructuras._(
      referencia: normalizeDisplayText(referencia),
      alto: alto,
      ancho: ancho,
      color: color == null ? null : normalizeDisplayText(color),
      vidrio: vidrio == null ? null : normalizeDisplayText(vidrio),
      structureReference: structureReference == null
          ? null
          : normalizeDisplayText(structureReference),
      quantity: quantity,
      ubicacion: ubicacion == null ? null : normalizeDisplayText(ubicacion),
      porcentajeInstalacion: porcentajeInstalacion,
      piece: piece,
      totalPieces: totalPieces,
      installationSteps: installationSteps,
      installationStatus: installationStatus,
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
      structureReference: structureReference,
      quantity: quantity,
      ubicacion: ubicacion,
      porcentajeInstalacion:
          porcentajeInstalacion ?? this.porcentajeInstalacion,
      piece: piece,
      totalPieces: totalPieces,
      installationSteps: installationSteps,
      installationStatus: installationStatus,
    );
  }
}
