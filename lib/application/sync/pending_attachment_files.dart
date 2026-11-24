import 'dart:convert';

import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domain/entities/seguimiento/seguimiento_attachment.dart';
import 'package:skala/domain/repositories/pending_attachment_repository.dart';

// Fix: error 3 — las fotos encoladas iban en base64 dentro de la fila de la
// cola; una fila >2 MB rompía la lectura de TODA la cola en Android ("Row too
// big to fit into CursorWindow"). Ahora van a archivo y el payload lleva 'fileKey'.
class PendingAttachmentFiles {
  PendingAttachmentFiles(this._store, {AppLogger? logger})
    : _logger = logger ?? AppLogger.instance;

  static const _tag = 'PendingSync';
  final PendingAttachmentRepository _store;
  final AppLogger _logger;

  /// Guarda cada adjunto en disco y devuelve lo que va en el payload.
  Future<List<Map<String, String>>> persist(
    String entryId,
    List<SeguimientoAttachment> attachments,
  ) async {
    final stamp = DateTime.now().microsecondsSinceEpoch;
    final safeId = entryId.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
    final result = <Map<String, String>>[];
    for (final (index, attachment) in attachments.indexed) {
      final fileKey = '${safeId}_${stamp}_$index.jpg';
      try {
        await _store.save(fileKey, base64Decode(attachment.base64Content));
        result.add({'fileName': attachment.fileName, 'fileKey': fileKey});
      } on StorageException catch (e) {
        // Fix: si no se puede escribir el archivo, la foto no se pierde: va en
        // línea como antes.
        _logger.warning('Foto pendiente en línea (sin archivo): $e', tag: _tag);
        result.add(_inlineOne(attachment));
      }
    }
    return result;
  }

  /// Formato anterior (base64 en línea); para casos sin almacén de archivos.
  static List<Map<String, String>> inline(
    List<SeguimientoAttachment> attachments,
  ) => [for (final attachment in attachments) _inlineOne(attachment)];

  static Map<String, String> _inlineOne(SeguimientoAttachment attachment) => {
    'fileName': attachment.fileName,
    'base64Content': attachment.base64Content,
  };

  /// Lee adjuntos del payload: 'fileKey' (nuevo) o 'base64Content' (entradas
  /// encoladas antes de este cambio).
  Future<List<SeguimientoAttachment>> load(
    List<dynamic>? raw,
    String Function(int index) fallbackName,
  ) async {
    final result = <SeguimientoAttachment>[];
    for (final (index, item) in (raw ?? const []).whereType<Map>().indexed) {
      final content = await _content(item);
      if (content == null || content.isEmpty) continue;
      final name = (item['fileName'] as String? ?? '').trim();
      result.add(
        SeguimientoAttachment(
          fileName: name.isNotEmpty ? name : fallbackName(index),
          base64Content: content,
        ),
      );
    }
    return result;
  }

  Future<String?> _content(Map<dynamic, dynamic> item) async {
    final fileKey = (item['fileKey'] as String? ?? '').trim();
    if (fileKey.isEmpty) return (item['base64Content'] as String?)?.trim();
    // Fix: un error de lectura (StorageException) se propaga para que la
    // entrada quede en cola; solo un archivo que ya no existe se omite.
    final bytes = await _store.read(fileKey);
    if (bytes == null) {
      _logger.warning('Foto pendiente $fileKey no existe; se omite', tag: _tag);
      return null;
    }
    return base64Encode(bytes);
  }

  /// Borra los archivos de una entrada ya enviada.
  Future<void> deleteFiles(Map<String, dynamic> payload) async {
    final raw = payload['attachments'];
    if (raw is! List) return;
    for (final item in raw.whereType<Map>()) {
      final fileKey = (item['fileKey'] as String? ?? '').trim();
      if (fileKey.isNotEmpty) await _store.delete(fileKey);
    }
  }
}