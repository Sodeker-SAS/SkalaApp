import 'package:skala/application/seguimiento/seguimiento_attachment_name.dart';
import 'package:skala/domain/entities/seguimiento/seguimiento_attachment.dart';

List<SeguimientoAttachment> parseSeguimientoPendingAttachments(
  String publicacionId,
  Map<String, dynamic> payload,
) {
  final rawAttachments = payload['attachments'];
  if (rawAttachments is List) {
    final result = <SeguimientoAttachment>[];
    for (final (index, raw) in rawAttachments.whereType<Map>().indexed) {
      final content = (raw['base64Content'] as String? ?? '').trim();
      if (content.isEmpty) continue;
      final name = (raw['fileName'] as String? ?? '').trim();
      result.add(
        SeguimientoAttachment(
          fileName: name.isNotEmpty
              ? name
              : buildSeguimientoAttachmentName(publicacionId, index),
          base64Content: content,
        ),
      );
    }
    return result;
  }

  final legacyImages =
      (payload['imagenesBase64'] as List?)?.whereType<String>().toList() ??
      const <String>[];
  return [
    for (final (index, content) in legacyImages.indexed)
      SeguimientoAttachment(
        fileName: buildSeguimientoAttachmentName(publicacionId, index),
        base64Content: content,
      ),
  ];
}
