import 'package:skala/core/text/display_text_normalizer.dart';

class ListadoEstructuras {
  final String referencia;
  final double alto;
  final double ancho;
  final String color;
  final String vidrio;
  final String ubicacion;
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
    required double alto,
    required double ancho,
    required String color,
    required String vidrio,
    required String ubicacion,
    required double porcentajeInstalacion,
  }) {
    return ListadoEstructuras._(
      referencia: normalizeDisplayText(referencia),
      alto: alto,
      ancho: ancho,
      color: normalizeDisplayText(color),
      vidrio: normalizeDisplayText(vidrio),
      ubicacion: normalizeDisplayText(ubicacion),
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
