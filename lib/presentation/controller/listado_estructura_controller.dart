import 'package:flutter/material.dart';
import 'package:skala/aplication/lista_obras/cargar_listas_obras.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/error/error_mapper.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domian/entities/listado_estructuras.dart';

class ListadoEstructurasController extends ChangeNotifier {
  ListadoEstructurasController(this._cargarListadoEstructuras);

  final CargarListasObras _cargarListadoEstructuras;

  List<ListadoEstructuras>? estructuras;
  bool busy = false;
  String? errorMessage;

  Future<void> cargarEstructuras() async {
    busy = true;
    errorMessage = null;
    notifyListeners();

    try {
      estructuras = await _cargarListadoEstructuras();
    } on AppException catch (e, st) {
      AppLogger.instance.error(
        'Error cargando listado de estructuras',
        error: e,
        stackTrace: st,
        tag: 'ListadoEstructuras',
      );
      errorMessage = ErrorMapper.toUserMessage(e);
    } catch (e, st) {
      AppLogger.instance.error(
        'Error inesperado cargando listado de estructuras',
        error: e,
        stackTrace: st,
        tag: 'ListadoEstructuras',
      );
      errorMessage = ErrorMapper.fromObject(e);
    } finally {
      busy = false;
      notifyListeners();
    }
  }
}
