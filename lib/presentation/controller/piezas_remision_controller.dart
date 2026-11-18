import 'package:flutter/foundation.dart';
import 'package:skala/application/piezas/cargar_piezas_remision.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/error/error_mapper.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domain/entities/pieza_obra.dart';

// Fix: tab Detalles de la remisión lista una fila por pieza desde
// GET /api/v1/piezas?codigo_remision= (la OP se repite: 1/8, 2/8...).
class PiezasRemisionController extends ChangeNotifier {
  PiezasRemisionController(this._loadPieces);

  final CargarPiezasRemisionUseCase _loadPieces;

  List<PiezaObra>? pieces;
  bool busy = false;
  String? errorMessage;
  String? _remissionCode;

  // Fix: el buscador del tab Detalles filtra por OP o descripción.
  List<PiezaObra> filterPieces(String query) {
    final list = pieces ?? const <PiezaObra>[];
    final text = query.trim().toLowerCase();
    if (text.isEmpty) return list;
    return list
        .where(
          (p) =>
              p.productionOrder.toLowerCase().contains(text) ||
              p.description.toLowerCase().contains(text),
        )
        .toList(growable: false);
  }

  Future<void> loadPieces({required String remissionCode}) async {
    _remissionCode = remissionCode;
    busy = true;
    errorMessage = null;
    notifyListeners();

    try {
      pieces = await _loadPieces(remissionCode: remissionCode);
    } on AppException catch (e, st) {
      _logError('Error cargando piezas de la remisión', e, st);
      errorMessage = ErrorMapper.toUserMessage(e);
    } catch (e, st) {
      _logError('Error inesperado cargando piezas de la remisión', e, st);
      errorMessage = ErrorMapper.fromObject(e);
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> reload() async {
    final code = _remissionCode;
    if (code == null) return;
    await loadPieces(remissionCode: code);
  }

  void _logError(String message, Object error, StackTrace stackTrace) {
    AppLogger.instance.error(
      message,
      error: error,
      stackTrace: stackTrace,
      tag: 'PiezasRemision',
    );
  }
}
