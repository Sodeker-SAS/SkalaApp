import 'dart:convert';

import 'package:skala/application/sync/pending_attachment_files.dart';
import 'package:skala/application/seguimiento/seguimiento_attachment_name.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/core/media/seguimiento_image_compressor.dart';
import 'package:skala/domain/entities/seguimiento/publicacion_seguimiento.dart';
import 'package:skala/domain/entities/seguimiento/seguimiento_attachment.dart';
import 'package:skala/domain/repositories/pending_sync_repository.dart';
import 'package:skala/domain/repositories/seguimiento_repository.dart';

class GuardarPublicacionSeguimientoUseCase {
  GuardarPublicacionSeguimientoUseCase(
    this._repository, {
    PendingSyncRepository? pending,
    PendingAttachmentFiles? attachmentFiles,
    AppLogger? logger,
  }) : _pending = pending,
       _attachmentFiles = attachmentFiles,
       _logger = logger ?? AppLogger.instance;

  final SeguimientoRepository _repository;
  final PendingSyncRepository? _pending;
  // Fix: fotos de la cola en archivo (error 3); null = formato en línea.
  final PendingAttachmentFiles? _attachmentFiles;
  final AppLogger _logger;

  static const String defaultPhotoDescription = 'Registro fotográfico';

  Future<PublicacionSeguimiento> call(
    PublicacionSeguimiento publicacion,
  ) async {
    if (!publicacion.isFromRemision && publicacion.projectCode.trim().isEmpty) {
      throw const ValidationException(
        'La publicación no tiene obra ni remisión asociada',
      );
    }

    final guardada = await _repository.guardarPublicacion(
      _withDefaultDescription(publicacion),
    );

    final attachments = await _buildAttachments(guardada);

    try {
      await _repository.enviarPublicacion(guardada, attachments);
    } on AppException catch (e) {
      final pending = _pending;

      if (pending == null) rethrow;
      if (e is! NetworkException && e is! AuthException) rethrow;
      _logger.warning(
        'Publicación no enviada; cola local: $e',
        tag: 'Seguimiento',
      );
      final entryId = 'seguimiento_${guardada.id}';
      final files = _attachmentFiles;
      await pending.enqueue(
        PendingSyncEntry(
          id: entryId,
          type: PendingSyncEntry.typeSeguimiento,
          payload: {
            'id': guardada.id,
            'texto': guardada.texto,
            'codigosRemision': guardada.codigosRemision,
            'fechaIso': guardada.fecha.toIso8601String(),
            // Fix: codigo_obra y adjuntos con nombre para el flush (paso 5).
            'projectCode': guardada.projectCode,
            'remisionCode': guardada.remisionCode,
            // Fix: en la cola solo va la clave del archivo, no el base64.
            'attachments': files != null
                ? await files.persist(entryId, attachments)
                : PendingAttachmentFiles.inline(attachments),
          },
          createdAtIso: DateTime.now().toIso8601String(),
        ),
      );
    }

    return guardada;
  }

  // Fix: comprime, codifica en base64 y asigna nombre automático por imagen.
  Future<List<SeguimientoAttachment>> _buildAttachments(
    PublicacionSeguimiento publicacion,
  ) async {
    final result = <SeguimientoAttachment>[];
    final paths = publicacion.rutasImagen;
    // Fix: código del nombre = remisión donde se publicó; si no, la obra.
    final code = publicacion.isFromRemision
        ? publicacion.remisionCode!.trim()
        : publicacion.projectCode.trim();
    for (var index = 0; index < paths.length; index++) {
      final path = paths[index];
      try {
        final bytes = await _repository.leerImagenLocal(path);
        final compressed = SeguimientoImageCompressor.comprimir(bytes);
        result.add(
          SeguimientoAttachment(
            fileName: buildSeguimientoAttachmentName(
              code: code,
              source: publicacion.imageSourceAt(index),
              publicacionId: publicacion.id,
              index: index,
            ),
            base64Content: base64Encode(compressed),
          ),
        );
      } catch (e, st) {
        // Fix: si una imagen falla, se omite en vez de bloquear toda la publicación.
        _logger.warning(
          'No se pudo procesar imagen de seguimiento: $path ($e)',
          tag: 'Seguimiento',
        );
        _logger.error(
          'Comprimir/leer imagen de seguimiento',
          error: e,
          stackTrace: st,
          tag: 'Seguimiento',
        );
      }
    }
    return result;
  }

  PublicacionSeguimiento _withDefaultDescription(
    PublicacionSeguimiento publicacion,
  ) {
    if (publicacion.texto.trim().isNotEmpty) return publicacion;
    return PublicacionSeguimiento(
      id: publicacion.id,
      texto: defaultPhotoDescription,
      codigosRemision: publicacion.codigosRemision,
      fecha: publicacion.fecha,
      rutasImagen: publicacion.rutasImagen,
      syncedAt: publicacion.syncedAt,
      projectCode: publicacion.projectCode,
      remisionCode: publicacion.remisionCode,
      // Fix: sin esto, publicaciones solo con fotos perdían el origen (todo "galeria").
      imageSources: publicacion.imageSources,
    );
  }
}
