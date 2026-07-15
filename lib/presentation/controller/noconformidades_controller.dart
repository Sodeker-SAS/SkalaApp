import 'package:flutter/foundation.dart';
import 'package:skala/aplication/noconformidades/buscar_noconformidad_por_codigo.dart';
import 'package:skala/aplication/noconformidades/cargar_noconformidades.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/error/error_mapper.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domian/entities/noconformidad/noconformidad.dart';

// Refactor: estado de listado; sin datos mock ni ImagePicker aquí.
class NoconformidadesController extends ChangeNotifier {
  NoconformidadesController(
    this._cargarNoconformidades,
    this._buscarPorCodigo,
  );

  final CargarNoconformidadesUseCase _cargarNoconformidades;
  final BuscarNoconformidadPorCodigoUseCase _buscarPorCodigo;

  List<Noconformidad> items = const [];
  bool cargando = false;
  String? errorMessage;

  Future<void> cargar() async {
    cargando = true;
    errorMessage = null;
    notifyListeners();

    try {
      items = await _cargarNoconformidades();
    } on AppException catch (e, st) {
      AppLogger.instance.error(
        'Error cargando no-conformidades',
        error: e,
        stackTrace: st,
        tag: 'Noconformidades',
      );
      errorMessage = ErrorMapper.toUserMessage(e);
      items = const [];
    } catch (e, st) {
      AppLogger.instance.error(
        'Error inesperado cargando no-conformidades',
        error: e,
        stackTrace: st,
        tag: 'Noconformidades',
      );
      errorMessage = ErrorMapper.fromObject(e);
      items = const [];
    } finally {
      cargando = false;
      notifyListeners();
    }
  }

  // Fix: solo resuelve el borrador; la UI abre la pantalla de registro.
  Future<Noconformidad?> buscarPorCodigo(String codigoEscaneado) async {
    errorMessage = null;
    notifyListeners();

    try {
      final encontrada = await _buscarPorCodigo(codigoEscaneado);
      if (encontrada == null) {
        errorMessage = 'No se encontró un detalle con ese código';
        notifyListeners();
        return null;
      }

      if (items.any((item) => item.op == encontrada.op)) {
        errorMessage = 'Esta no conformidad ya está en la lista';
        notifyListeners();
        return null;
      }

      return encontrada;
    } on AppException catch (e, st) {
      AppLogger.instance.error(
        'Error buscando no-conformidad por código',
        error: e,
        stackTrace: st,
        tag: 'Noconformidades',
      );
      errorMessage = ErrorMapper.toUserMessage(e);
      notifyListeners();
      return null;
    } catch (e, st) {
      AppLogger.instance.error(
        'Error inesperado buscando no-conformidad',
        error: e,
        stackTrace: st,
        tag: 'Noconformidades',
      );
      errorMessage = ErrorMapper.fromObject(e);
      notifyListeners();
      return null;
    }
  }

  // Fix: Guarda solo tras confirmar en la pantalla de registro.
  void guardar(Noconformidad item) {
    if (items.any((e) => e.op == item.op)) {
      errorMessage = 'Esta no conformidad ya está en la lista';
      notifyListeners();
      return;
    }
    items = [...items, item];
    errorMessage = null;
    notifyListeners();
  }
}
