import 'dart:async';

import 'package:flutter/material.dart';
import 'package:skala/application/remisiones/cargar_remisiones.dart';
import 'package:skala/application/remisiones/cargar_remisiones_por_conductor.dart';
import 'package:skala/application/remisiones/precargar_detalles_remisiones.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/error/error_mapper.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/core/text/display_text_normalizer.dart';
import 'package:skala/domain/entities/estado_remision.dart';
import 'package:skala/domain/entities/remision.dart';
import 'package:skala/presentation/utils/fecha_format_utils.dart';

class ListadoRemisionController extends ChangeNotifier {
  final TextEditingController buscarremisioncontroller =
      TextEditingController();

  final TextEditingController fechaControllerRemision = TextEditingController();

  DateTime? fechaseleccionadaremision;

  // Fix: default configurable por pantalla; solo aplica sin búsqueda ni filtro explícito.
  Set<EstadoRemision> _estadosPorDefecto = {
    EstadoRemision.creado,
    EstadoRemision.enTransito,
  };

  void configurarEstadosPorDefecto(Set<EstadoRemision> estados) {
    _estadosPorDefecto = estados;
  }

  List<Remision>? remisiones;

  bool busy = false;
  // Fix: mensaje visible cuando falla carga / no hay cache offline.
  String? errorMessage;

  EstadoRemision? estadoRemisionSeleccionado;

  final CargarRemisionesUseCase _cargarRemisiones;
  final CargarRemisionesPorConductorUseCase? _cargarRemisionesPorConductor;
  final PrecargarDetallesRemisionesUseCase _precargarDetalles;

  // Fix: cancela precarga previa al recargar o dispose (no deja cola HTTP).
  int _precargaGeneration = 0;

  Future<void> cargarRemisiones({required String consecutivoObra}) {
    // Fix: listado filtrado por contrato (referencia = consecutivo API).
    return _ejecutarCarga(
      () => _cargarRemisiones(consecutivoObra: consecutivoObra),
    );
  }

  // Fix: listado "Mis remisiones" del conductor logueado (rol conductor).
  Future<void> cargarRemisionesPorConductor({required String identificacion}) {
    final useCase = _cargarRemisionesPorConductor;
    if (useCase == null) {
      throw StateError(
        'Controller no configurado para listar remisiones por conductor',
      );
    }
    return _ejecutarCarga(() => useCase(identificacion: identificacion));
  }

  Future<void> _ejecutarCarga(Future<List<Remision>> Function() cargar) async {
    busy = true;
    errorMessage = null;
    notifyListeners();
    try {
      remisiones = await cargar();
      final lista = remisiones;
      if (lista != null && lista.isNotEmpty) {
        // Fix: UI no espera; solo GET si falta en SQLite + throttle (protege API).
        unawaited(_iniciarPrecargaDetalles(lista));
      }
    } on AppException catch (e, st) {
      AppLogger.instance.error(
        'Error cargando remisiones',
        error: e,
        stackTrace: st,
        tag: 'Remisiones',
      );
      errorMessage = ErrorMapper.toUserMessage(e);
    } catch (e, st) {
      AppLogger.instance.error(
        'Error inesperado cargando remisiones',
        error: e,
        stackTrace: st,
        tag: 'Remisiones',
      );
      errorMessage = ErrorMapper.fromObject(e);
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> _iniciarPrecargaDetalles(List<Remision> lista) async {
    final gen = ++_precargaGeneration;
    await _precargarDetalles(
      lista,
      generation: gen,
      isCancelled: () => gen != _precargaGeneration,
    );
  }

  List<Remision> get remisionesFiltradas {
    final todas = remisiones ?? [];
    final termino = normalizeDisplayText(buscarremisioncontroller.text);

    bool mismaFecha(DateTime a, DateTime b) {
      return a.year == b.year && a.month == b.month && a.day == b.day;
    }

    Iterable<Remision> resultado = todas;
    if (termino.isNotEmpty) {
      // Fix: buscador también matchea por nombre de obra, no solo por código.
      resultado = resultado.where(
        (remision) =>
            remision.codigoRemision.toString().contains(termino) ||
            remision.nombreObra.contains(termino),
      );
    }
    // Fix: TODOS no filtra; null o todos equivalen a mostrar todas las remisiones.
    final estadoFiltro = estadoRemisionSeleccionado;
    if (estadoFiltro != null && estadoFiltro != EstadoRemision.todos) {
      resultado = resultado.where(
        (remision) =>
            EstadoRemision.fromCode(remision.estadoRemision) == estadoFiltro,
      );
    } else if (termino.isEmpty) {
      // Fix: sin filtro de estado ni búsqueda, mostrar el default de esta pantalla.
      resultado = resultado.where((remision) {
        final estado = EstadoRemision.fromCode(remision.estadoRemision);
        return _estadosPorDefecto.contains(estado);
      });
    }
    if (fechaseleccionadaremision != null) {
      resultado = resultado.where(
        (remision) =>
            mismaFecha(remision.fechaRemision, fechaseleccionadaremision!),
      );
    }
    return resultado.toList();
  }

  void setEstadosSeleccionados(EstadoRemision? estados) {
    estadoRemisionSeleccionado = estados;
    notifyListeners();
  }

  void clearSearch() {
    buscarremisioncontroller.clear();
  }

  // Fix: filtro por fecha requiere notifyListeners; la page solo abre el picker.
  void setFechaSeleccionada(DateTime? fecha) {
    fechaseleccionadaremision = fecha;
    if (fecha != null) {
      fechaControllerRemision.text = formatearFechaSinHora(fecha);
    }
    notifyListeners();
  }

  void clearFechaSeleccionada() {
    fechaseleccionadaremision = null;
    fechaControllerRemision.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    _precargaGeneration++;
    buscarremisioncontroller.dispose();
    fechaControllerRemision.dispose();
    super.dispose();
  }

  ListadoRemisionController(
    this._cargarRemisiones,
    this._precargarDetalles, {
    CargarRemisionesPorConductorUseCase? cargarRemisionesPorConductor,
  }) : _cargarRemisionesPorConductor = cargarRemisionesPorConductor {
    buscarremisioncontroller.addListener(notifyListeners);
  }

  void buscarPorCodigoRemision(String codigoEscaneado) {
    final normalizado = normalizeDisplayText(codigoEscaneado);

    if (normalizado.isEmpty) return;

    buscarremisioncontroller.text = normalizado;
  }
}
