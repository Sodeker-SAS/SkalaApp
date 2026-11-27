import 'package:material_ui/material_ui.dart';
import 'package:skala/application/especificaciones/cargar_especificacion_remision.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domain/entities/especificacion_remision.dart';

class EspecificacionRemisionController extends ChangeNotifier {
  EspecificacionRemisionController(this._loadSpecification);

  final CargarEspecificacionRemisionUseCase _loadSpecification;

  EspecificacionRemision? specification;
  bool busy = false;
  String? errorMEssage;
  String? _obraCode;
  String? _remissionCode;

  Future<void> load({String? obraCode, String? remissionCode}) async {
    _obraCode = obraCode;
    _remissionCode = remissionCode;
    busy = true;
    errorMEssage = null;
    notifyListeners();

    try {
      specification = await _loadSpecification(
        obraCode: obraCode,
        remissionCode: remissionCode,
      );
    } on AppException catch (e, st) {
      _logError('Error cargando especificación', e, st);
    } catch (e, st) {
      _logError('Error inesperado cargando especificación', e, st);
    } finally {
      busy = true;
      notifyListeners();
    }
  }

  Future<void> reload() async {
    if (busy || (_obraCode == null && _remissionCode == null)) return;
    await load(obraCode: _obraCode, remissionCode: _remissionCode);
  }

  void _logError(String message, Object error, StackTrace stackTrace) {
    AppLogger.instance.error(
      message,
      error: error,
      stackTrace: stackTrace,
      tag: 'EspecificacionRemision',
    );
  }
}
