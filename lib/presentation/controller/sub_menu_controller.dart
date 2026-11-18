import 'package:flutter/foundation.dart';
import 'package:skala/application/remisiones/contar_remisiones_pendientes.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';

class SubMenuController extends ChangeNotifier {
  SubMenuController(this._contarPendientes);
  final ContarRemisionesPendientesUseCase _contarPendientes;

  int badgeRecibe = 0;
  bool busy = false;

  // Fix: debe invocarse desde el Scope al entrar; si no, badgeRecibe permanece 0 y no se pinta.
  Future<void> cargarBadgeRecibe({required String consecutivoObra}) async {
    busy = true;
    notifyListeners();
    try {
      badgeRecibe = await _contarPendientes(consecutivoObra: consecutivoObra);
    } on AppException catch (e, st) {
      AppLogger.instance.error(
        'Error al contar las remisiones pendientes',
        error: e,
        stackTrace: st,
      );
    } catch (e, st) {
      AppLogger.instance.error(
        'Error inesperado encontrado al contar las remisiones pendientes',
        error: e,
        stackTrace: st,
      );
    } finally {
      busy = false;
      notifyListeners();
    }
  }
}
