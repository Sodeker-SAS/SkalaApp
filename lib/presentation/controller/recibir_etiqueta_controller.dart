import 'package:flutter/widgets.dart';
import 'package:skala/application/detalle_remision/validar_firma_remision.dart';
import 'package:skala/application/piezas/enviar_recepcion_pieza_escaneada.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/error/error_mapper.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domain/entities/etiqueta.dart';
import 'package:skala/domain/entities/pieza_obra.dart';
import 'package:skala/domain/entities/recibido_estado.dart';

class RecibirEtiquetaController extends ChangeNotifier {
  RecibirEtiquetaController(
    this._enviarRecepcion,
    this._validateReception,
    this.etiqueta,
    this.piece,
  ) : recibidoController = TextEditingController(
        // Fix: RECIBIDO abre con la cantidad de la etiqueta (escanear = llegó).
        text: etiqueta.cantidad.toString(),
      ) {
    // Fix: recalcula el color del botón CANTIDAD mientras se escribe.
    recibidoController.addListener(notifyListeners);
  }

  // Fix: POST /api/v1/piezas/recibe-obra (antes /remision/{codigo}/recepcion).
  final EnviarRecepcionPiezaEscaneadaUseCase _enviarRecepcion;
  // Refactor: misma regla de recibido que DetallesRemisionDetallesController, vía use case.
  final ValidarFirmaRemisionUseCase _validateReception;
  final Etiqueta etiqueta;
  // Fix: pieza de /api/v1/piezas (total_piezas, descripción) de esta etiqueta.
  final PiezaObra piece;
  final TextEditingController recibidoController;

  bool busy = false;
  String? errorMessage;

  RecibidoEstado get recibidoEstado => _validateReception.evaluarRecibido(
    recibidoController.text,
    etiqueta.cantidad,
  );

  Future<bool> guardar() async {
    final cantidad = int.tryParse(recibidoController.text.trim());
    if (cantidad == null || cantidad < 0) {
      errorMessage = 'Ingresa una cantidad recibida válida';
      notifyListeners();
      return false;
    }

    busy = true;
    errorMessage = null;
    notifyListeners();
    try {
      await _enviarRecepcion(
        etiqueta: etiqueta,
        piece: piece,
        receivedQuantity: cantidad,
      );
      return true;
    } on AppException catch (e, st) {
      AppLogger.instance.error(
        'Error guardando recepción de etiqueta',
        error: e,
        stackTrace: st,
        tag: 'Recepcion',
      );
      errorMessage = ErrorMapper.toUserMessage(e);
      return false;
    } catch (e, st) {
      AppLogger.instance.error(
        'Error inesperado guardando recepción',
        error: e,
        stackTrace: st,
        tag: 'Recepcion',
      );
      errorMessage = ErrorMapper.fromObject(e);
      return false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    recibidoController.dispose();
    super.dispose();
  }
}
