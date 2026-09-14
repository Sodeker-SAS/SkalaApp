import 'dart:async';

import 'package:flutter/material.dart';
import 'package:skala/application/detalle_remision/cargar_detalles_remision_detalles.dart';
import 'package:skala/application/remisiones/cargar_remisiones.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/error/error_mapper.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/core/text/display_text_normalizer.dart';
import 'package:skala/domain/entities/detalles_remision/detalles_remision_detalles.dart';
import 'package:skala/domain/entities/nivel_progreso_instalacion.dart';
import 'package:skala/domain/entities/remision.dart';
import 'package:skala/presentation/utils/porcentaje_format_utils.dart';

// Fix: "Listado de estructuras" mostraba mock sin relación con la obra; ahora
// lista las remisiones reales y expande sus detalles (OPs) en la misma pantalla.
class ListadoRemisionesObraController extends ChangeNotifier {
  ListadoRemisionesObraController(
    this._cargarRemisiones,
    this._cargarDetalles, {
    void Function(String codigo)? invalidateDetalleFetchCache,
  }) : _invalidateDetalleFetchCache = invalidateDetalleFetchCache {
    buscarController.addListener(notifyListeners);
  }

  final CargarRemisionesUseCase _cargarRemisiones;
  final CargarDetallesRemisionDetalles _cargarDetalles;
  // Fix: limpia memoria del fetch cache para que refrescarDetalles vuelva a la API.
  final void Function(String codigo)? _invalidateDetalleFetchCache;

  final TextEditingController buscarController = TextEditingController();
  List<Remision>? remisiones;
  bool busy = false;
  String? errorMessage;
  // Fix: filtro Bajo/Medio/Completo sobre OPs (avance), no estado de remisión.
  NivelProgresoInstalacion? filtroAvance;

  // Fix: código de la remisión expandida; cache evita re-pedir detalles ya cargados.
  String? remisionExpandidaCodigo;
  final Map<String, Future<List<DetallesRemisionDetalles>>> _detallesCache = {};
  // Fix: copia resuelta de _detallesCache para poder filtrar la búsqueda de
  // forma síncrona (un Future no se puede inspeccionar sin esperarlo).
  final Map<String, List<DetallesRemisionDetalles>> _detallesResueltos = {};
  // Fix: cancela la precarga previa si se recarga el listado o se hace dispose.
  int _precargaGeneration = 0;
  static const _delayPrecargaBusqueda = Duration(seconds: 1);

  Future<void> cargarRemisiones({required String consecutivoObra}) async {
    busy = true;
    errorMessage = null;
    notifyListeners();

    try {
      remisiones = await _cargarRemisiones(consecutivoObra: consecutivoObra);
      final lista = remisiones;
      if (lista != null && lista.isNotEmpty) {
        // Fix: UI no espera; solo así la búsqueda puede encontrar por OP/descripción.
        unawaited(_precargarDetallesParaBusqueda(lista));
      }
    } on AppException catch (e, st) {
      AppLogger.instance.error(
        'Error cargando remisiones de la obra',
        error: e,
        stackTrace: st,
        tag: 'ListadoRemisionesObra',
      );
      errorMessage = ErrorMapper.toUserMessage(e);
    } catch (e, st) {
      AppLogger.instance.error(
        'Error inesperado cargando remisiones de la obra',
        error: e,
        stackTrace: st,
        tag: 'ListadoRemisionesObra',
      );
      errorMessage = ErrorMapper.fromObject(e);
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  List<Remision> get remisionesFiltradas {
    final todas = remisiones ?? const [];
    final termino = normalizeDisplayText(buscarController.text);
    if (termino.isEmpty) return todas.toList();

    return todas
        .where((remision) => _coincideBusqueda(remision, termino))
        .toList();
  }

  // Fix: busca por código de remisión y, si ya se resolvió (ver
  // _precargarDetallesParaBusqueda/_obtenerDetalles), también por OP/descripción
  // de sus artículos.
  bool _coincideBusqueda(Remision remision, String termino) {
    if (remision.codigoRemision.contains(termino)) return true;
    final detalles = _detallesResueltos[remision.codigoRemision];
    if (detalles == null) return false;
    return detalles.any(
      (detalle) =>
          detalle.op.contains(termino) || detalle.descripcion.contains(termino),
    );
  }

  // Fix: aplica Bajo/Medio/Completo al % de instalación de cada OP.
  List<DetallesRemisionDetalles> filtrarDetallesPorAvance(
    List<DetallesRemisionDetalles> detalles,
  ) {
    final avance = filtroAvance;
    if (avance == null || avance == NivelProgresoInstalacion.todos) {
      return detalles;
    }
    return detalles
        .where(
          (item) =>
              nivelPorcentajeInstalacion(item.porcentajeInstalacion) == avance,
        )
        .toList();
  }

  bool get hayFiltroActivo {
    final query = buscarController.text.trim();
    final avance = filtroAvance;
    return query.isNotEmpty ||
        (avance != null && avance != NivelProgresoInstalacion.todos);
  }

  void setFiltroAvance(NivelProgresoInstalacion? nivel) {
    filtroAvance = nivel;
    notifyListeners();
  }

  void clearSearch() {
    buscarController.clear();
  }

  // Fix: alterna expandir/colapsar; solo dispara el GET la primera vez por remisión (cache por código).
  void toggleExpandir(Remision remision) {
    final codigo = remision.codigoRemision;
    if (remisionExpandidaCodigo == codigo) {
      remisionExpandidaCodigo = null;
    } else {
      remisionExpandidaCodigo = codigo;
      _obtenerDetalles(codigo);
    }
    notifyListeners();
  }

  Future<List<DetallesRemisionDetalles>>? detallesFuture(
    String codigoRemision,
  ) {
    return _detallesCache[codigoRemision];
  }

  // Fix: anillo OP quedaba viejo al volver de Instalar; se invalidaba putIfAbsent.
  Future<void> refrescarDetalles(String codigoRemision) async {
    final codigo = codigoRemision.trim();
    if (codigo.isEmpty) return;

    _detallesCache.remove(codigo);
    _detallesResueltos.remove(codigo);
    _invalidateDetalleFetchCache?.call(codigo);
    notifyListeners();

    try {
      await _obtenerDetalles(codigo);
    } catch (e, st) {
      AppLogger.instance.error(
        'Error refrescando detalles tras Instalar',
        error: e,
        stackTrace: st,
        tag: 'ListadoRemisionesObra',
      );
    }
  }

  // Fix: único punto que dispara el GET de detalles; lo reutilizan toggleExpandir
  // y la precarga de búsqueda para no duplicar peticiones por remisión.
  Future<List<DetallesRemisionDetalles>> _obtenerDetalles(String codigo) {
    return _detallesCache.putIfAbsent(codigo, () {
      final future = _cargarDetalles(consecutivo: codigo);
      // Fix: guarda el resultado resuelto para que remisionesFiltradas pueda
      // comparar de forma síncrona; un error aquí no debe romper el Future
      // original (el FutureBuilder de la UI lo sigue recibiendo tal cual).
      future
          .then((detalles) {
            _detallesResueltos[codigo] = detalles;
            notifyListeners();
          })
          .catchError((_) {});
      return future;
    });
  }

  // Fix: trae los detalles de todas las remisiones en segundo plano (throttle
  // de 1s entre cada una, mismo criterio que PrecargarDetallesRemisionesUseCase)
  // para que la búsqueda por OP/descripción funcione sin esperar a que el
  // usuario expanda cada remisión manualmente.
  Future<void> _precargarDetallesParaBusqueda(List<Remision> remisiones) async {
    final gen = ++_precargaGeneration;
    for (final remision in remisiones) {
      if (gen != _precargaGeneration) return;
      final codigo = remision.codigoRemision.trim();
      if (codigo.isEmpty || _detallesCache.containsKey(codigo)) continue;
      try {
        await _obtenerDetalles(codigo);
      } catch (_) {
        // Fix: una remisión con error no debe detener la precarga de las demás.
      }
      if (gen != _precargaGeneration) return;
      await Future<void>.delayed(_delayPrecargaBusqueda);
    }
  }

  @override
  void dispose() {
    _precargaGeneration++;
    buscarController.dispose();
    super.dispose();
  }
}
