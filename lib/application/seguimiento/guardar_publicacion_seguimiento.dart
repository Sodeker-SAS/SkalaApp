import 'dart:convert';
import 'dart:io';

import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/core/media/seguimiento_image_compressor.dart';
import 'package:skala/domain/entities/seguimiento/publicacion_seguimiento.dart';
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
    // Fix: se guarda local primero para que la publicación aparezca ya en
    // la UI aunque el envío remoto falle o tarde.
    final guardada = await _repository.guardarPublicacion(publicacion);

    final imagenesBase64 = await _comprimirImagenes(guardada.rutasImagen);

    try {
      await _repository.enviarPublicacion(guardada, imagenesBase64);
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
            'imagenesBase64': imagenesBase64,
          },
          createdAtIso: DateTime.now().toIso8601String(),
        ),
      );
    }

    return guardada;
  }

  Future<List<String>> _comprimirImagenes(List<String> rutas) async {
    final resultado = <String>[];
    for (final ruta in rutas) {
      try {
        final bytes = await File(ruta).readAsBytes();
        final comprimida = SeguimientoImageCompressor.comprimir(bytes);
        resultado.add(base64Encode(comprimida));
      } catch (e, st) {
        // Fix: si una imagen falla, se omite en vez de bloquear toda la publicación.
        _logger.warning(
          'No se pudo procesar imagen de seguimiento: $ruta ($e)',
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
    return resultado;
  }
}
