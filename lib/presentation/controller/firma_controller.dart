import 'package:flutter/foundation.dart';
import 'package:signature/signature.dart';
import 'package:skala/application/firma/enviar_firima_remision.dart';
import 'package:skala/application/firma/guardar_firma.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/error/error_mapper.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/core/media/firma_image_compressor.dart';
import 'package:skala/domain/entities/tipo_firma_remision.dart';

class FirmaController extends ChangeNotifier {
  FirmaController(
    this._guardarFirma,
    this._enviarFirmaRemision, {
    required this.tipo,
    required this.codigoRemision,
    // Fix: observación del tab DETALLES; viaja con firma_transportador.
    this.observacion = '',
  }) : signatureController = SignatureController();

  final GuardarFirmaUseCase _guardarFirma;
  final EnviarFirimaRemision _enviarFirmaRemision;
  final TipoFirmaRemision tipo;
  final String codigoRemision;
  final String observacion;
  final SignatureController signatureController;

  bool busy = false;
  String? errorMessage;

  bool get tieneTrazos => signatureController.isNotEmpty;

  void clear() => signatureController.clear();

  Future<bool> guardarFirma() async {
    if (!tieneTrazos) {
      errorMessage = 'Dibuja tu firma antes de guardar';
      notifyListeners();
      return false;
    }

    busy = true;
    errorMessage = null;
    notifyListeners();

    try {
      final bytes = await signatureController.toPngBytes();
      if (bytes == null || bytes.isEmpty) {
        throw const ValidationException('No se pudo exportar la firma');
      }
      final comprimida = FirmaImageCompressor.comprimir(bytes);

      await _guardarFirma(
        pngBytes: comprimida,
        fecha: DateTime.now(),
        tipo: tipo,
      );
      AppLogger.instance.info(
        'Firma guardada en cache local (${tipo.name})',
        tag: 'Firma',
      );

      await _enviarFirmaRemision.call(
        codigoRemision: codigoRemision,
        pngBytes: comprimida,
        tipo: tipo,
        observacion: observacion,
      );

      AppLogger.instance.info(
        'Firma enviada al backend (${tipo.name})',
        tag: 'Firma',
      );
      return true;
    } on AppException catch (e, st) {
      AppLogger.instance.error(
        'Error guardando firma',
        error: e,
        stackTrace: st,
        tag: 'Firma',
      );
      errorMessage = ErrorMapper.toUserMessage(e);
      return false;
    } catch (e, st) {
      AppLogger.instance.error(
        'Error inesperado guardando firma',
        error: e,
        stackTrace: st,
        tag: 'Firma',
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
    signatureController.dispose();
    super.dispose();
  }
}
