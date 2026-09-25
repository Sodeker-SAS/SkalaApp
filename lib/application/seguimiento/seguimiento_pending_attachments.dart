import 'package:skala/application/seguimiento/seguimiento_attachment_name.dart';
import 'package:skala/domain/entities/seguimiento/seguimiento_attachment.dart';
import 'package:skala/domain/entities/seguimiento/seguimiento_image_source.dart';

// Fix: lee adjuntos del payload de la cola. Soporta el formato nuevo
// ('attachments' con nombre) y el viejo ('imagenesBase64' sin nombre), para
// no perder publicaciones encoladas antes de este cambio.
List<SeguimientoAttachment> parseSeguimientoPendingAttachments(
  String publicacionId,
  Map<String, dynamic> payload,
) {
  // Fix: pendientes sin nombre guardado usan el formato nuevo; el origen no se
  // conoce, así que se asume galería.
  String fallbackName(int index) => buildSeguimientoAttachmentName(
    code: _pendingCode(payload),
    source: SeguimientoImageSource.gallery,
    publicacionId: publicacionId,
    index: index,
  );

  final rawAttachments = payload['attachments'];
  if (rawAttachments is List) {
    final result = <SeguimientoAttachment>[];
    for (final (index, raw) in rawAttachments.whereType<Map>().indexed) {
      final content = (raw['base64Content'] as String? ?? '').trim();
      if (content.isEmpty) continue;
      final name = (raw['fileName'] as String? ?? '').trim();
      result.add(
        SeguimientoAttachment(
          fileName: name.isNotEmpty ? name : fallbackName(index),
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
        fileName: fallbackName(index),
        base64Content: content,
      ),
  ];
}

// Fix: mismo criterio que al publicar: remisión si existe; si no, la obra.
String _pendingCode(Map<String, dynamic> payload) {
  final remision = (payload['remisionCode'] as String? ?? '').trim();
  if (remision.isNotEmpty) return remision;
  return (payload['projectCode'] as String? ?? '').trim();
}
