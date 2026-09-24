import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domain/entities/outgoing_push.dart';
import 'package:skala/domain/repositories/push_sender_repository.dart';

class NotifyDriverSignedUseCase {
  NotifyDriverSignedUseCase(
    this._repository, {
    required List<String> recipientExternalIds,
    AppLogger? logger,
  }) : _recipientExternalIds = recipientExternalIds,
       _logger = logger ?? AppLogger.instance;

  static const _tag = 'Push';
  final PushSenderRepository _repository;
  final List<String> _recipientExternalIds;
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
    final obra = nombreObra.trim();

    final push = OutgoingPush(
      title: 'Remisión #$codigo en tránsito',
      message: obra.isEmpty
          ? 'La remisión #$codigo de la obra $obra ha sido firmada por el conductor y se encuentra en tránsito.'
          : 'La remisión #$codigo de la obra $obra ha sido firmada por el conductor y se encuentra en tránsito.',
      data: {
        'codigo_remision': codigo,
        if (obra.isNotEmpty) 'nombre_obra': obra,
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
}
