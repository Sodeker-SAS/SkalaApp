import 'dart:convert';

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
    AppLogger? logger,
  }) : _pending = pending,
       _logger = logger ?? AppLogger.instance;

  final SeguimientoRepository _repository;
  final PendingSyncRepository? _pending;
  final AppLogger _logger;

  Future<PublicacionSeguimiento> call(
    PublicacionSeguimiento publicacion,
  ) async {
    // Fix: sin obra el backend la rechaza; no guardar algo que nunca se enviará.
    if (publicacion.projectCode.trim().isEmpty) {
      throw const ValidationException('La publicación no tiene obra asociada');
    }

    // Fix: se guarda local primero para que la publicación aparezca ya en
    // la UI aunque el envío remoto falle o tarde.
    final guardada = await _repository.guardarPublicacion(publicacion);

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
      await pending.enqueue(
        PendingSyncEntry(
          id: 'seguimiento_${guardada.id}',
          type: PendingSyncEntry.typeSeguimiento,
          payload: {
            'id': guardada.id,
            'texto': guardada.texto,
            'codigosRemision': guardada.codigosRemision,
            'fechaIso': guardada.fecha.toIso8601String(),
            // Fix: codigo_obra y adjuntos con nombre para el flush (paso 5).
            'projectCode': guardada.projectCode,
            'attachments': [
              for (final attachment in attachments)
                {
                  'fileName': attachment.fileName,
                  'base64Content': attachment.base64Content,
                },
            ],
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
    for (var index = 0; index < paths.length; index++) {
      final path = paths[index];
      try {
        final bytes = await _repository.leerImagenLocal(path);
        final compressed = SeguimientoImageCompressor.comprimir(bytes);
        result.add(
          SeguimientoAttachment(
            fileName: buildSeguimientoAttachmentName(publicacion.id, index),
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
}
