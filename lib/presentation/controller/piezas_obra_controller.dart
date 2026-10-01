import 'package:flutter/widgets.dart';
import 'package:skala/application/piezas/cargar_piezas_obra.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/error/error_mapper.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domain/entities/pieza_obra.dart';

// Fix: tab Instalar de la obra lista piezas de GET /api/v1/piezas?codigo_obra=
// (antes: remisiones expandibles con sus OPs).
class PiezasObraController extends ChangeNotifier {
  PiezasObraController(this._loadPieces) {
    searchController.addListener(notifyListeners);
  }

  final CargarPiezasObraUseCase _loadPieces;

  final TextEditingController searchController = TextEditingController();
  List<PiezaObra>? pieces;
  bool busy = false;
  String? errorMessage;
  String? _obraCode;

  bool get hasActiveSearch => searchController.text.trim().isNotEmpty;

  // Fix: búsqueda local por OP, descripción o remisión.
  List<PiezaObra> get filteredPieces {
    final list = pieces ?? const <PiezaObra>[];
    final query = searchController.text.trim().toLowerCase();
    if (query.isEmpty) return list;
    return list
        .where(
          (p) =>
              p.productionOrder.toLowerCase().contains(query) ||
              p.description.toLowerCase().contains(query) ||
              p.remissions.any((r) => r.toLowerCase().contains(query)),
        )
        .toList(growable: false);
  }

  Future<void> loadPieces({required String obraCode}) async {
    _obraCode = obraCode;
    busy = true;
    errorMessage = null;
    notifyListeners();

    try {
      pieces = await _loadPieces(obraCode: obraCode);
    } on AppException catch (e, st) {
      _logError('Error cargando piezas de la obra', e, st);
      errorMessage = ErrorMapper.toUserMessage(e);
    } catch (e, st) {
      _logError('Error inesperado cargando piezas de la obra', e, st);
      errorMessage = ErrorMapper.fromObject(e);
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> reload() async {
    final code = _obraCode;
    // Fix: no encimar cargas (refresh al entrar al tab + pull-to-refresh).
    if (code == null || busy) return;
    await loadPieces(obraCode: code);
  }

  void clearSearch() => searchController.clear();

  void _logError(String message, Object error, StackTrace stackTrace) {
    AppLogger.instance.error(
      message,
      error: error,
      stackTrace: stackTrace,
      tag: 'PiezasObra',
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }
}
