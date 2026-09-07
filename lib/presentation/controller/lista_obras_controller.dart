import 'package:flutter/material.dart';
import 'package:skala/application/obras/cargar_obras.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/error/error_mapper.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/core/text/display_text_normalizer.dart';
import 'package:skala/domian/entities/obra.dart';
import 'package:skala/domian/entities/estado_obra.dart';

class ListaObrasController extends ChangeNotifier {
  final TextEditingController buscarcontroller = TextEditingController();
  // Fix: controller dedicado para mostrar la fecha como texto del campo.
  final TextEditingController fechaController = TextEditingController();

  List<Obra>? obras;

  bool busy = false;
  // Fix: filtro por estado API (CREADO/RADICADO), ya no int.
  String? _estadoObraFiltro;
  EstadoObra? get estadoSeleccionado => _estadoObraFiltro == null
      ? null
      : EstadoObra.fromApiEstado(_estadoObraFiltro!);
  String? errorMessage;
  ListaObrasController(this._cargarObras) {
    buscarcontroller.addListener(notifyListeners);
  }
  final CargarObrasUseCase _cargarObras;

  int get totalObras => obras?.length ?? 0;

  List<Obra> get obrasFiltradas {
    final todas = obras ?? [];
    // Fix: el hint dice "Buscar obra" pero solo filtraba dirección/referencia, no el nombre.
    final termino = normalizeDisplayText(buscarcontroller.text);

    bool mismaFecha(DateTime a, DateTime b) {
      return a.year == b.year && a.month == b.month && a.day == b.day;
    }

    Iterable<Obra> resultado = todas;
    if (termino.isNotEmpty) {
      resultado = resultado.where(
        (obra) =>
            obra.nombreobra.contains(termino) ||
            obra.direccion.contains(termino) ||
            obra.referencia.contains(termino),
      );
    }
    if (_estadoObraFiltro != null) {
      resultado = resultado.where(
        (obra) => obra.estado.toUpperCase() == _estadoObraFiltro,
      );
    }
    if (fechaSeleccionada != null) {
      resultado = resultado.where(
        (obra) => mismaFecha(obra.fechaCreacion, fechaSeleccionada!),
      );
    }
    return resultado.toList();
  }

  // Fix: filtro por estado en capa presentation/controller; la UI solo delega el toggle.
  void setEstadosSeleccionados(EstadoObra? estados) {
    // Fix: null o TODAS = sin filtro; resto guarda apiValue string.
    final valor = estados?.code;
    _estadoObraFiltro = (valor == null || valor.isEmpty)
        ? null
        : valor.toUpperCase();
    notifyListeners();
  }

  void clearSearch() {
    buscarcontroller.clear();
  }

  Future<void> cargarObras() async {
    busy = true;
    // Fix: limpia error previo; si falla, obras null + errorMessage (no spinner eterno).
    errorMessage = null;
    notifyListeners();

    try {
      obras = await _cargarObras();
    } on AppException catch (e, st) {
      AppLogger.instance.error(
        'Error cargando obras',
        error: e,
        stackTrace: st,
        tag: 'Obras',
      );
      errorMessage = ErrorMapper.toUserMessage(e);
    } catch (e, st) {
      AppLogger.instance.error(
        'Error inesperado cargando obras',
        error: e,
        stackTrace: st,
        tag: 'Obras',
      );
      errorMessage = ErrorMapper.fromObject(e);
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    buscarcontroller.dispose();
    fechaController.dispose();
    super.dispose();
  }

  // Fix: estado de filtro por fecha; fechaController muestra el valor en el TextField.
  DateTime? fechaSeleccionada;

  String _formatearFecha(DateTime fecha) {
    final dia = fecha.day.toString().padLeft(2, '0');
    final mes = fecha.month.toString().padLeft(2, '0');
    return '$dia/$mes/${fecha.year}';
  }

  void setFechaSeleccionada(DateTime? fecha) {
    fechaSeleccionada = fecha;
    if (fecha != null) {
      fechaController.text = _formatearFecha(fecha);
    }
    notifyListeners();
  }

  void clearFechaSeleccionada() {
    fechaSeleccionada = null;
    fechaController.clear();
    notifyListeners();
  }
}
