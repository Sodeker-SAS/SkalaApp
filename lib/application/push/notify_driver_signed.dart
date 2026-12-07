import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domain/entities/outgoing_push.dart';
import 'package:skala/domain/entities/remision.dart';
import 'package:skala/domain/repositories/push_sender_repository.dart';
import 'package:skala/domain/repositories/remision_repository.dart';

class NotifyDriverSignedUseCase {
  NotifyDriverSignedUseCase(
    this._repository, {
    required List<String> recipientExternalIds,
    RemisionRepository? remisiones,
    AppLogger? logger,
  }) : _recipientExternalIds = recipientExternalIds,
       _remisiones = remisiones,
       _logger = logger ?? AppLogger.instance;

  static const _tag = 'Push';
  final PushSenderRepository _repository;
  final List<String> _recipientExternalIds;
  // Fix: cache del conductor para enviar nombre de obra y fecha en el push.
  final RemisionRepository? _remisiones;
  final AppLogger _logger;

  Future<void> call({
    required String codigoRemision,
    String nombreObra = '',
  }) async {
    final codigo = codigoRemision.trim();
    if (codigo.isEmpty || _recipientExternalIds.isEmpty) {
      _logger.warning('Push de firma omitida: codigo o rol destinatario vacío');
      return;
    }
    final cached = await _findCached(codigo);
    final obra = nombreObra.trim().isNotEmpty
        ? nombreObra.trim()
        : (cached?.nombreObra.trim() ?? '');
    final fecha = cached?.fechaRemision;
    final hasFecha = fecha != null && fecha.millisecondsSinceEpoch != 0;

    final push = OutgoingPush(
      title: 'Remisión #$codigo en tránsito',
      // Fix: antes ambas ramas eran iguales ("de la obra  ha sido…" sin nombre).
      message: obra.isEmpty
          ? 'La remisión #$codigo ha sido firmada por el conductor y se encuentra en tránsito.'
          : 'La remisión #$codigo de la obra $obra ha sido firmada por el conductor y se encuentra en tránsito.',
      data: {
        'codigo_remision': codigo,
        if (obra.isNotEmpty) 'nombre_obra': obra,
        // Fix: el receptor la lee en remisionFromPushData (antes usaba la de hoy).
        if (hasFecha) 'fecha_remision': fecha.toIso8601String(),
      },
    );
    try {
      await _repository.sendToUsers(_recipientExternalIds, push);
    } on AppException catch (e) {
      _logger.warning('No se pudo enviar el push de firma: $e', tag: _tag);
    } catch (e, st) {
      _logger.error(
        'Error inesperado en el enviado de push firma',
        error: e,
        stackTrace: st,
        tag: _tag,
      );
    }
  }

  // Fix: si la cache falla, el push sale igual solo con el código.
  Future<Remision?> _findCached(String codigo) async {
    final remisiones = _remisiones;
    if (remisiones == null) return null;
    try {
      return await remisiones.findCachedByCode(codigo);
    } on AppException catch (e) {
      _logger.warning('Sin datos de obra para el push: $e', tag: _tag);
      return null;
    }
  }
}
