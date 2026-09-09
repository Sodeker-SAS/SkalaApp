import 'package:flutter/material.dart';
import 'package:skala/application/lista_obras/cargar_listas_obras.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/error/error_mapper.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domian/entities/listado_estructuras.dart';
import 'package:skala/domian/entities/nivel_progreso_instalacion.dart';
import 'package:skala/presentation/utils/porcentaje_format_utils.dart';

class ListadoEstructurasController extends ChangeNotifier {
  ListadoEstructurasController(this._cargarListadoEstructuras) {
    buscarController.addListener(notifyListeners);
  }

  final TextEditingController buscarController = TextEditingController();
  final CargarListasObras _cargarListadoEstructuras;

  List<ListadoEstructuras>? estructuras;
  bool busy = false;
  String? errorMessage;
  NivelProgresoInstalacion? filtroAvance;

  bool get hayFiltroActivo {
    final query = buscarController.text.trim();
    final avance = filtroAvance;
    return query.isNotEmpty ||
        (avance != null && avance != NivelProgresoInstalacion.todos);
  }

  // Fix: búsqueda y filtro de avance en controller; la page solo muestra estructurasFiltradas.
  List<ListadoEstructuras> get estructurasFiltradas {
    final todas = estructuras ?? [];
    final query = buscarController.text.trim().toLowerCase();

    Iterable<ListadoEstructuras> resultado = todas;
    if (query.isNotEmpty) {
      // Fix: ubicacion/vidrio/color ahora son opcionales (ver ListadoEstructuras).
      resultado = resultado.where(
        (item) =>
            item.referencia.toLowerCase().contains(query) ||
            (item.ubicacion ?? '').toLowerCase().contains(query) ||
            (item.vidrio ?? '').toLowerCase().contains(query) ||
            (item.color ?? '').toLowerCase().contains(query),
      );
    }

    final avance = filtroAvance;
    // Fix: TODOS no filtra; antes guardar todos dejaba la lista vacía.
    if (avance != null && avance != NivelProgresoInstalacion.todos) {
      resultado = resultado.where(
        (item) =>
            nivelPorcentajeInstalacion(item.porcentajeInstalacion) == avance,
      );
    }

    return resultado.toList();
  }

  void setFiltroAvance(NivelProgresoInstalacion? nivel) {
    filtroAvance = nivel;
    notifyListeners();
  }

  void clearSearch() {
    buscarController.clear();
  }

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

  @override
  void dispose() {
    buscarController.dispose();
    super.dispose();
  }
}
