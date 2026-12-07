import 'package:skala/application/instalacion/avance_instalacion_payload.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domain/repositories/etiqueta_repository.dart';
import 'package:skala/domain/repositories/instalacion_pieza_repository.dart';
import 'package:skala/domain/repositories/instalacion_repository.dart';

// Refactor: flush de typePorcentaje fuera de FlushPendingSync (≤300 líneas);
// por pieza usa el endpoint nuevo, entradas viejas el de etiqueta.
class PorcentajePendingFlush {
  PorcentajePendingFlush({
    required EtiquetaRepository etiqueta,
    required InstalacionRepository instalacion,
    required InstalacionPiezaRepository instalacionPieza,
    required AppLogger logger,
  }) : _etiqueta = etiqueta,
       _instalacion = instalacion,
       _instalacionPieza = instalacionPieza,
       _logger = logger;

  final EtiquetaRepository _etiqueta;
  final InstalacionRepository _instalacion;
  final InstalacionPiezaRepository _instalacionPieza;
  final AppLogger _logger;

  Future<void> call(Map<String, dynamic> payload) async {
    // Fix: por pieza (endpoint nuevo); entradas viejas solo traen 'codigo'.
    final porPieza = AvanceInstalacionPayload.esPorPieza(payload);
    final codigo = porPieza
        ? AvanceInstalacionPayload.localKey(payload)
        : (payload['codigo'] as String? ?? '').trim();
    final porcentaje = (payload['porcentaje'] as num?)?.toDouble();
    if (codigo.isEmpty || porcentaje == null) {
      throw const ValidationException('Payload de porcentaje inválido');
    }
    if (porPieza) {
      await _instalacionPieza.enviarAvance(
        AvanceInstalacionPayload.fromPayload(payload),
      );
    } else {
      await _etiqueta.actualizarPorcentajeInstalacion(
        codigo: codigo,
        porcentaje: porcentaje,
      );
    }
    // Fix: marca sincronizado (soporte purga 7 días). Si falla, solo se loguea
    // aquí (no se deja propagar) para no reencolar y reenviar duplicado.
    try {
      await _instalacion.marcarSincronizado(codigo);
    } on StorageException catch (e, st) {
      _logger.warning(
        'Porcentaje flusheado; no se pudo marcar sincronizado: $e',
        tag: 'PendingSync',
      );
      _logger.error(
        'Marcar sincronizado tras flush',
        error: e,
        stackTrace: st,
        tag: 'PendingSync',
      );
    }
  }
}
