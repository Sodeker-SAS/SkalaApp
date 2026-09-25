import 'package:skala/domain/entities/seguimiento/seguimiento_image_source.dart';

// Fix: nombre generado por la app:
// seguimiento_<código>_<galeria|foto><6 caracteres>_<n>.jpg
// <código> = remisión si se publicó en ella; si no, la obra.
// <6 caracteres> = id de la publicación en base 36 (últimos 6). Determinístico
// para que un reenvío desde la cola use el mismo nombre.
String buildSeguimientoAttachmentName({
  required String code,
  required SeguimientoImageSource source,
  required String publicacionId,
  required int index,
}) {
  return 'seguimiento_${code}_${source.fileLabel}'
      '${_shortCode(publicacionId)}_${index + 1}.jpg';
}

String _shortCode(String publicacionId) {
  final trimmed = publicacionId.trim();
  final id = int.tryParse(trimmed);
  // Fix: id no numérico (no debería pasar) → se usa el texto tal cual.
  final base36 = id != null ? id.toRadixString(36) : trimmed;
  final padded = base36.padLeft(6, '0');
  return padded.substring(padded.length - 6);
}
