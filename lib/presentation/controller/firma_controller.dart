import 'package:flutter/foundation.dart';
import 'package:signature/signature.dart';
import 'package:skala/aplication/firma/guardar_firma.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/error/error_mapper.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domian/entities/tipo_firma_remision.dart';

// Refactor: orquesta canvas (UI) y persistencia vía GuardarFirmaUseCase.
class FirmaController extends ChangeNotifier {
  FirmaController(this._guardarFirma, {required this.tipo})
    : signatureController = SignatureController();

  final GuardarFirmaUseCase _guardarFirma;
  // Fix: destina el PNG al slot transportado o recibido según el botón FIRMAR.
  final TipoFirmaRemision tipo;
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

      await _guardarFirma(
        pngBytes: bytes,
        fecha: DateTime.now(),
        tipo: tipo,
      );
      AppLogger.instance.info(
        'Firma guardada en cache local (${tipo.name})',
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
