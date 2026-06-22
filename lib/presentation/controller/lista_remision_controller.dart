import 'package:flutter/material.dart';
import 'package:skala/aplication/remisiones/cargar_remisiones.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domian/entities/estado_remision.dart';
import 'package:skala/domian/entities/remision.dart';

class ListadoRemisionController extends ChangeNotifier {
  final TextEditingController buscarremisioncontroller =
      TextEditingController();
  final TextEditingController fechaControllerRemision = TextEditingController();
  DateTime? fechaseleccionadaremision;
  List<Remision>? remisiones;

  bool busy = false;
  EstadoRemision? estadoRemisionSeleccionado;

  ListadoRemisionController(this._cargarRemisiones);
  final CargarRemisionesUseCase _cargarRemisiones;

  Future<void> cargarRemisiones() async {
    busy = true;
    notifyListeners();
    try {
      remisiones = await _cargarRemisiones();
    } on AppException catch (e, st) {
      AppLogger.instance.error(
        'Error cargando remisiones',
        error: e,
        stackTrace: st,
      );
    } catch (e, st) {
      AppLogger.instance.error(
        'Error inesperado cargando remisiones',
        error: e,
        stackTrace: st,
      );
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  void setEstadosSeleccionados(EstadoRemision? estados) {
    estadoRemisionSeleccionado = estados;
    notifyListeners();
  }
}
