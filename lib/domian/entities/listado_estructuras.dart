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

  const ListadoEstructuras._({
    required this.referencia,
    required this.alto,
    required this.ancho,
    required this.color,
    required this.vidrio,
    required this.ubicacion,
    required this.porcentajeInstalacion,
  });

  factory ListadoEstructuras({
    required String referencia,
    double? alto,
    double? ancho,
    String? color,
    String? vidrio,
    String? ubicacion,
    required double porcentajeInstalacion,
  }) {
    return ListadoEstructuras._(
      referencia: normalizeDisplayText(referencia),
      alto: alto,
      ancho: ancho,
      color: color == null ? null : normalizeDisplayText(color),
      vidrio: vidrio == null ? null : normalizeDisplayText(vidrio),
      ubicacion: ubicacion == null ? null : normalizeDisplayText(ubicacion),
      porcentajeInstalacion: porcentajeInstalacion,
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
    );
  }
}
