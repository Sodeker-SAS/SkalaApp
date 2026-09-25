import 'package:skala/domain/entities/seguimiento/seguimiento_image_source.dart';

class PublicacionSeguimiento {
  const PublicacionSeguimiento({
    required this.id,
    required this.texto,
    required this.codigosRemision,
    required this.fecha,
    this.rutasImagen = const [],
    this.syncedAt,
    this.projectCode = '',
    this.remisionCode,
    this.imageSources = const [],
  });

  final String id;
  final String texto;
  final List<String> codigosRemision;
  final DateTime fecha;
  final List<String> rutasImagen;
  final DateTime? syncedAt;
  final String projectCode;
  final String? remisionCode;
  final List<SeguimientoImageSource> imageSources;

  bool perteneceARemision(String codigoRemision) {
    return codigosRemision.contains(codigoRemision);
  }

  bool get tieneImagenes => rutasImagen.isNotEmpty;

  bool get isFromRemision => remisionCode != null && remisionCode!.isNotEmpty;

  SeguimientoImageSource imageSourceAt(int index) {
    return index < imageSources.length
        ? imageSources[index]
        : SeguimientoImageSource.gallery;
  }
}
