import 'package:flutter/widgets.dart';
import 'package:skala/application/instalacion_referencia/cargar_referencias_obra.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/error/error_mapper.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domain/entities/architectural_reference.dart';

/// Pestaña Instalar de la obra: referencias arquitectónicas con filtro rápido
/// por estado y búsqueda (el buscador de la cabecera de la obra).
class ReferenciasObraController extends ChangeNotifier {
  ReferenciasObraController(this._load) {
    searchController.addListener(notifyListeners);
  }

  final CargarReferenciasObraUseCase _load;

  final TextEditingController searchController = TextEditingController();
  List<ArchitecturalReference>? references;
  FiltroReferencias filter = FiltroReferencias.todas;
  bool busy = false;
  String? errorMessage;
  String? _obraCode;

  String? get obraCode => _obraCode;

  bool get hasActiveSearch => searchController.text.trim().isNotEmpty;

  Map<FiltroReferencias, int> get counts =>
      CargarReferenciasObraUseCase.conteos(references ?? const []);

  List<ArchitecturalReference> get visibleReferences =>
      CargarReferenciasObraUseCase.filtrar(
        CargarReferenciasObraUseCase.buscar(
          references ?? const [],
          searchController.text,
        ),
        filter,
      );

  /// Tocar el filtro activo lo quita (vuelve a «todas»).
  void toggleFilter(FiltroReferencias value) {
    filter = filter == value ? FiltroReferencias.todas : value;
    notifyListeners();
  }

  Future<void> load({required String obraCode}) async {
    _obraCode = obraCode;
    busy = true;
    errorMessage = null;
    notifyListeners();
    try {
      references = await _load(obraCode);
    } on AppException catch (e, st) {
      _logError(e, st);
      errorMessage = ErrorMapper.toUserMessage(e);
    } catch (e, st) {
      _logError(e, st);
      errorMessage = ErrorMapper.fromObject(e);
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> reload() async {
    final code = _obraCode;
    if (code == null || busy) return;
    await load(obraCode: code);
  }

  void clearSearch() => searchController.clear();

  void _logError(Object error, StackTrace stackTrace) {
    AppLogger.instance.error(
      'Error cargando referencias de la obra',
      error: error,
      stackTrace: stackTrace,
      tag: 'InstalacionReferencia',
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }
}
