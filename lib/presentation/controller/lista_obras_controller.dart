import 'package:flutter/material.dart';
import 'package:skala/application/obras/cargar_obras.dart';
import 'package:skala/application/remisiones/contar_remisiones_pendientes.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/error/error_mapper.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/core/text/display_text_normalizer.dart';
import 'package:skala/domain/entities/obra.dart';
import 'package:skala/domain/entities/estado_obra.dart';

class ListaObrasController extends ChangeNotifier {
  final TextEditingController buscarcontroller = TextEditingController();
  final TextEditingController fechaController = TextEditingController();

  List<Obra>? obras;

  bool busy = false;
  String? _estadoObraFiltro;
  EstadoObra? get estadoSeleccionado => _estadoObraFiltro == null
      ? null
      : EstadoObra.fromApiEstado(_estadoObraFiltro!);
  String? errorMessage;

  int _visibleCount = CargarObrasUseCase.pageSize;
  bool _loadMoreLocked = false;

  ListaObrasController(this._cargarObras, this._contarPendientes) {
    buscarcontroller.addListener(_onBusquedaChanged);
  }
  final CargarObrasUseCase _cargarObras;
  final ContarRemisionesPendientesUseCase _contarPendientes;

  final Map<String, int> _pendientesPorObra = {};
  final Set<String> _cargandoPendientes = {};

  int? pendientesDe(Obra obra) => _pendientesPorObra[obra.referencia];

  Future<void> cargarPendientes(Obra obra) async {
    final referencia = obra.referencia;
    if (obra.totalRemisiones == 0) {
      if (_pendientesPorObra[referencia] != 0) {
        _pendientesPorObra[referencia] = 0;
        notifyListeners();
      }
      return;
    }
    if (referencia.isEmpty ||
        _pendientesPorObra.containsKey(referencia) ||
        _cargandoPendientes.contains(referencia)) {
      return;
    }
    _cargandoPendientes.add(referencia);
    try {
      final total = await _contarPendientes(consecutivoObra: referencia);
      _pendientesPorObra[referencia] = total;
      notifyListeners();
    } catch (e, st) {
      AppLogger.instance.error(
        'Error al contar pendientes de la obra $referencia',
        error: e,
        stackTrace: st,
        tag: 'Obras',
      );
    } finally {
      _cargandoPendientes.remove(referencia);
    }
  }

  int get totalObras => obras?.length ?? 0;

  List<Obra> get _filtradasCompletas {
    final todas = obras ?? [];
    final termino = normalizeDisplayText(buscarcontroller.text);

    bool mismaFecha(DateTime a, DateTime b) {
      return a.year == b.year && a.month == b.month && a.day == b.day;
    }

    Iterable<Obra> resultado = todas;
    if (termino.isEmpty) {
      resultado = resultado.where(
        (obra) =>
            obra.totalRemisiones > 0 &&
            obra.estado.toUpperCase() != EstadoObra.anulado.code &&
            obra.estado.toUpperCase() != EstadoObra.finalizado.code,
      );
    } else {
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

  List<Obra> get obrasFiltradas {
    final completas = _filtradasCompletas;
    if (completas.length <= _visibleCount) return completas;
    return completas.take(_visibleCount).toList();
  }

  bool get tieneMasObras => _visibleCount < _filtradasCompletas.length;

  void _resetPagina() {
    _visibleCount = CargarObrasUseCase.pageSize;
  }

  void _onBusquedaChanged() {
    _resetPagina();
    notifyListeners();
  }

  // Fix: añade otra página de 20 al llegar al final del scroll.
  void loadMore() {
    if (!tieneMasObras || busy || _loadMoreLocked) return;
    final antes = _visibleCount;
    final totalFiltradas = _filtradasCompletas.length;
    _visibleCount = (_visibleCount + CargarObrasUseCase.pageSize).clamp(
      0,
      totalFiltradas,
    );
    if (_visibleCount == antes) return;

    _loadMoreLocked = true;
    AppLogger.instance.info(
      'Obras loadMore: visible=$_visibleCount / $totalFiltradas',
      tag: 'Obras',
    );
    notifyListeners();
    Future<void>.delayed(const Duration(milliseconds: 350), () {
      _loadMoreLocked = false;
    });
  }

  void setEstadosSeleccionados(EstadoObra? estados) {
    final valor = estados?.code;
    _estadoObraFiltro = (valor == null || valor.isEmpty)
        ? null
        : valor.toUpperCase();
    _resetPagina();
    notifyListeners();
  }

  void clearSearch() {
    buscarcontroller.clear();
  }

  Future<void> cargarObras() async {
    busy = true;
    errorMessage = null;
    _resetPagina();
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
    buscarcontroller.removeListener(_onBusquedaChanged);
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
    _resetPagina();
    notifyListeners();
  }

  void clearFechaSeleccionada() {
    fechaSeleccionada = null;
    fechaController.clear();
    _resetPagina();
    notifyListeners();
  }
}
