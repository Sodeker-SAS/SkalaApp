import 'package:skala/application/seguimiento/seguimiento_attachment_name.dart';
import 'package:skala/application/sync/pending_attachment_files.dart';
import 'package:skala/domain/entities/seguimiento/seguimiento_attachment.dart';
import 'package:skala/domain/entities/seguimiento/seguimiento_image_source.dart';

// Fix: lee adjuntos del payload de la cola. Soporta 'attachments' con archivo
// ('fileKey', nuevo), con base64 en línea y el formato viejo ('imagenesBase64'),
// para no perder publicaciones encoladas antes de cada cambio.
Future<List<SeguimientoAttachment>> parseSeguimientoPendingAttachments(
  String publicacionId,
  Map<String, dynamic> payload,
  PendingAttachmentFiles files,
) async {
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
    return files.load(rawAttachments, fallbackName);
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