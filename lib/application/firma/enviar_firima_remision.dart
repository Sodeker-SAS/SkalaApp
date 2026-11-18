import 'dart:convert';

import 'package:skala/application/push/notify_driver_signed.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domain/entities/firma_digital.dart';
import 'package:skala/domain/entities/tipo_firma_remision.dart';
import 'package:skala/domain/repositories/firma_repository.dart';
import 'package:skala/domain/repositories/pending_sync_repository.dart';

class EnviarFirimaRemision {
  EnviarFirimaRemision(
    this._repository, {
    PendingSyncRepository? pending,
    NotifyDriverSignedUseCase? notifyDriverSigned,
    AppLogger? logger,
  }) : _pending = pending,
       _notifyDriverSigned = notifyDriverSigned,
       _logger = logger ?? AppLogger.instance;

  final FirmaRepository _repository;
  final PendingSyncRepository? _pending;
  final AppLogger _logger;
  final NotifyDriverSignedUseCase? _notifyDriverSigned;

  Future<void> call({
    required String codigoRemision,
    required List<int> pngBytes,
    required TipoFirmaRemision tipo,
    // Fix: observación del tab DETALLES (instalador); viaja con firma_recibe_obra.
    String observacion = '',
  }) async {
    final codigo = codigoRemision.trim();
    if (codigo.isEmpty) {
      throw const ValidationException('Código de remisión obligatorio');
    }
    if (pngBytes.isEmpty) {
      throw const ValidationException('No se pudo exportar la firma');
    }

    final fecha = DateTime.now();
    final firma = FirmaDigital(firmaB64: base64Encode(pngBytes), fecha: fecha);

    try {
      await _repository.enviarFirmaRemision(
        codigoRemision: codigo,
        firma: firma,
        tipo: tipo,
        observacion: observacion,
      );
      if (tipo == TipoFirmaRemision.transportadoPor) {
        await _notifyDriverSigned?.call(codigoRemision: codigo);
      }
    } on AppException catch (e) {
      final pending = _pending;
      // Fix: mismo patrón que instalación (P1-2 auditoría) — sin red la firma
      // queda en cola local en vez de perderse; se reintenta sola al volver
      // la conexión. Otros AppException (validación, etc.) siguen fallando
      // igual que antes: no tiene sentido reintentarlos solos.
      if (pending == null) rethrow;
      if (e is! NetworkException && e is! AuthException) rethrow;
      _logger.warning('Firma no enviada; cola local: $e', tag: 'Firma');
      await pending.enqueue(
        PendingSyncEntry(
          id: 'firma_${codigo}_${tipo.name}',
          type: PendingSyncEntry.typeFirma,
          payload: {
            'codigoRemision': codigo,
            'tipo': tipo.name,
            'firmaB64': firma.firmaB64,
            'fechaIso': fecha.toIso8601String(),
            if (observacion.trim().isNotEmpty)
              'observacion': observacion.trim(),
          },
          createdAtIso: fecha.toIso8601String(),
        ),
      );
    }
  }
}
