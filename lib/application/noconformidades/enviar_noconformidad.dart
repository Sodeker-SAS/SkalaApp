import 'dart:convert';

import 'package:skala/application/noconformidades/noconformidades_change_signal.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/core/media/seguimiento_image_compressor.dart';
import 'package:skala/domain/entities/noconformidad/noconformidad.dart';
import 'package:skala/domain/entities/seguimiento/seguimiento_attachment.dart';
import 'package:skala/domain/repositories/noconformidad_repository.dart';
import 'package:skala/domain/repositories/pending_sync_repository.dart';

/// Fix: antes la NC solo se guardaba en local y nunca llegaba al backend.
/// Ahora (mismo patrón que seguimientos): guarda local → comprime fotos →
/// POST /novedades/instalacion; sin red/sesión queda en cola y se reenvía sola.
class EnviarNoconformidadUseCase {
  EnviarNoconformidadUseCase(
    this._repository, {
    PendingSyncRepository? pending,
    NoconformidadesChangeSignal? changes,
    AppLogger? logger,
  }) : _pending = pending,
       _changes = changes,
       _logger = logger ?? AppLogger.instance;

  static const _tag = 'Noconformidad';
  final NoconformidadRepository _repository;
  final PendingSyncRepository? _pending;
  final NoconformidadesChangeSignal? _changes;
  final AppLogger _logger;

  // Fix: al terminar (enviada, encolada o rechazada) avisa a las listas.
  Future<Noconformidad> call(Noconformidad item) async {
    try {
      return await _send(item);
    } finally {
      _changes?.notify();
    }
  }

  Future<Noconformidad> _send(Noconformidad item) async {
    final registrada = item.registeredAt == null
        ? item.copyWith(registeredAt: DateTime.now())
        : item;
    await _repository.guardar(registrada);

    final attachments = await _buildAttachments(registrada);
    try {
      await _repository.enviar(registrada, attachments);
      _logger.info('No conformidad ${registrada.op} enviada', tag: _tag);
    } on AppException catch (e) {
      final pending = _pending;
      if (pending != null && (e is NetworkException || e is AuthException)) {
        _logger.warning('No conformidad no enviada; cola local: $e', tag: _tag);
        await pending.enqueue(_pendingEntry(registrada, attachments));
        return registrada;
      }
      // Fix: rechazo del backend (422, etc.) → se quita de local para que el
      // usuario pueda corregir y volver a registrarla (si no, "ya está en la lista").
      await _repository.eliminar(registrada.op);
      rethrow;
    }
    return registrada;
  }

  PendingSyncEntry _pendingEntry(
    Noconformidad item,
    List<SeguimientoAttachment> attachments,
  ) {
    return PendingSyncEntry(
      id: 'noconformidad_${item.op}',
      type: PendingSyncEntry.typeNoconformidad,
      payload: {
        'op': item.op,
        'productionOrder': item.displayOp,
        'piece': item.piece,
        'pieces': item.pieces,
        'descripcion': item.observacion,
        'fechaIso': item.registeredAt!.toIso8601String(),
        'attachments': [
          for (final attachment in attachments)
            {
              'fileName': attachment.fileName,
              'base64Content': attachment.base64Content,
            },
        ],
      },
      createdAtIso: DateTime.now().toIso8601String(),
    );
  }

  // Fix: comprime y codifica cada foto; si una falla se omite (no bloquea).
  Future<List<SeguimientoAttachment>> _buildAttachments(
    Noconformidad item,
  ) async {
    final result = <SeguimientoAttachment>[];
    for (var index = 0; index < item.imagenPaths.length; index++) {
      final path = item.imagenPaths[index];
      try {
        final bytes = await _repository.leerImagenLocal(path);
        result.add(
          SeguimientoAttachment(
            fileName: 'noconformidad_${item.displayOp}_${index + 1}.jpg',
            base64Content: base64Encode(
              SeguimientoImageCompressor.comprimir(bytes),
            ),
          ),
        );
      } catch (e) {
        // Fix: lectura o compresión fallida (no siempre AppException).
        _logger.warning('Foto de NC omitida: $path ($e)', tag: _tag);
      }
    }
    return result;
  }
}
