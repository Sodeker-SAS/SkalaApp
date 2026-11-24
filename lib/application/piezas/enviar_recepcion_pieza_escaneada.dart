import 'package:skala/application/detalle_remision/cargar_detalle_remision_general.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domain/entities/etiqueta.dart';
import 'package:skala/domain/entities/pieza_obra.dart';
import 'package:skala/domain/entities/recepcion_pieza.dart';
import 'package:skala/domain/repositories/recibe_obra_repository.dart';

// Fix: recibir desde el escáner usa POST /api/v1/piezas/recibe-obra (antes
// POST /remision/{codigo}/recepcion); estado 1 si RECIBIDO = cantidad de la
// etiqueta, si no 0. Misma cola offline que el tab Detalles.
// Fix: sin firma RECIBIDO POR la recepción solo se guarda en local y viaja
// con la firma (tab Detalles); con la remisión ya firmada se envía al momento.
class EnviarRecepcionPiezaEscaneadaUseCase {
  EnviarRecepcionPiezaEscaneadaUseCase(
    this._repository,
    this._loadRemissionGeneral, {
    AppLogger? logger,
  }) : _logger = logger ?? AppLogger.instance;

  static const _tag = 'Recepcion';

  final RecibeObraRepository _repository;
  final CargarDetalleRemisionGeneral _loadRemissionGeneral;
  final AppLogger _logger;

  Future<void> call({
    required Etiqueta etiqueta,
    required PiezaObra piece,
    required int receivedQuantity,
  }) async {
    if (receivedQuantity < 0) {
      throw const ValidationException('Cantidad recibida inválida');
    }
    final code = etiqueta.consecutivoRemision.trim();
    if (code.isEmpty) {
      throw const ValidationException('Código de remisión obligatorio');
    }

    if (await _hasRecibidoSignature(code)) {
      await _repository.enviarRecepcion(
        codigoRemision: code,
        piezas: [
          RecepcionPieza(
            productionOrder: piece.productionOrder,
            piece: piece.piece,
            receivedQuantity: receivedQuantity,
            expectedQuantity: etiqueta.cantidad,
          ),
        ],
      );
      return;
    }

    // Fix: el tab Detalles espera 1 por pieza; se guarda 1 (llegó) si coincide
    // con la cantidad de la etiqueta, si no 0, para no marcar falsa
    // discrepancia al firmar.
    final arrived = receivedQuantity == etiqueta.cantidad;
    await _repository.guardarRecepcionLocal(
      codigoRemision: code,
      piezas: [
        RecepcionPieza(
          productionOrder: piece.productionOrder,
          piece: piece.piece,
          receivedQuantity: arrived ? RecepcionPieza.defaultExpectedQuantity : 0,
        ),
      ],
    );
  }

  // Fix: si no se puede consultar la remisión (sin red ni cache) se asume sin
  // firma: se guarda solo en local, no se envía antes de firmar.
  Future<bool> _hasRecibidoSignature(String code) async {
    try {
      final general = await _loadRemissionGeneral(consecutivo: code);
      return general.firmaRecibida != null;
    } on AppException catch (e, st) {
      _logger.error(
        'No se pudo consultar la firma de $code; se guarda solo en local',
        error: e,
        stackTrace: st,
        tag: _tag,
      );
      return false;
    }
  }
}
