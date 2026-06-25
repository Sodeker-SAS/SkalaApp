import 'package:flutter/material.dart';
import 'package:skala/aplication/detalle_remision/cargar_detalle_remision_general.dart';
import 'package:skala/aplication/detalle_remision/cargar_detalles_remision_detalles.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domian/entities/detalles_remision/detalles_remision_detalles.dart';
import 'package:skala/domian/entities/detalles_remision/detalles_remision_general.dart';

class InfoEstucturaController extends ChangeNotifier {
  InfoEstucturaController(
    this._cargarDetalleRemisionGeneral,
    this._cargarDetallesRemisionDetalles,
  );
  bool busy = false;

  List<DetalleRemisionGeneral>? detalleRemisionGeneral;
  List<DetallesRemisionDetalles>? detallesRemisionDetalles;

  final CargarDetalleRemisionGeneral _cargarDetalleRemisionGeneral;
  final CargarDetallesRemisionDetalles _cargarDetallesRemisionDetalles;
  Future<void> cargarInfoEstructura() async {
    busy = true;
    notifyListeners();
    try {
      detalleRemisionGeneral = await _cargarDetalleRemisionGeneral();
    } on AppException catch (e, st) {
      AppLogger.instance.error(
        'Error cargando información de la estructura',
        error: e,
        stackTrace: st,
      );
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> cargarDetallesRemisionDetalles() async {
    busy = true;
    notifyListeners();
    try {
      detallesRemisionDetalles = await _cargarDetallesRemisionDetalles();
    } on AppException catch (e, st) {
      AppLogger.instance.error(
        'Error cargando detalles de la remisión',
        error: e,
        stackTrace: st,
      );
    } finally {
      busy = false;
      notifyListeners();
    }
  }
}
