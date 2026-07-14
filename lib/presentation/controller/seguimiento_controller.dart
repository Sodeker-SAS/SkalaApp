import 'package:flutter/material.dart';
import 'package:skala/aplication/remisiones/cargar_remisiones.dart';
import 'package:skala/aplication/seguimiento/cargar_publicaciones_seguimiento.dart';
import 'package:skala/aplication/seguimiento/guardar_publicacion_seguimiento.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domian/entities/remision.dart';
import 'package:skala/domian/entities/seguimiento/publicacion_seguimiento.dart';

class SeguimientoController extends ChangeNotifier {
  SeguimientoController({
    required CargarRemisionesUseCase cargarRemisiones,
    required CargarPublicacionesSeguimientoUseCase cargarPublicaciones,
    required GuardarPublicacionSeguimientoUseCase guardarPublicacion,
    // Fix: en tab Detalles filtra por esta remisión; null = feed standalone (todas).
    this.codigoRemisionContexto,
  }) : _cargarRemisiones = cargarRemisiones,
       _cargarPublicaciones = cargarPublicaciones,
       _guardarPublicacion = guardarPublicacion;

  final CargarRemisionesUseCase _cargarRemisiones;
  final CargarPublicacionesSeguimientoUseCase _cargarPublicaciones;
  final GuardarPublicacionSeguimientoUseCase _guardarPublicacion;

  final String? codigoRemisionContexto;

  final TextEditingController borradorController = TextEditingController();
  final ScrollController listScrollController = ScrollController();

  List<PublicacionSeguimiento> publicaciones = const [];
  List<Remision> remisionesParaAdjuntar = const [];
  final List<Remision> remisionesAdjuntas = [];

  bool cargandoPublicaciones = false;
  bool cargandoRemisiones = false;
  bool publicando = false;
  String? errorRemisiones;
  String? errorPublicaciones;

  bool get esContextoRemision =>
      codigoRemisionContexto != null && codigoRemisionContexto!.isNotEmpty;

  Future<void> cargarPublicaciones() async {
    cargandoPublicaciones = true;
    errorPublicaciones = null;
    notifyListeners();

    try {
      publicaciones = await _cargarPublicaciones(
        codigoRemision: codigoRemisionContexto,
      );
    } on AppException catch (e, st) {
      AppLogger.instance.error(
        'Error cargando publicaciones de seguimiento',
        error: e,
        stackTrace: st,
        tag: 'Seguimiento',
      );
      errorPublicaciones = 'No se pudo cargar el seguimiento';
      publicaciones = const [];
    } catch (e, st) {
      AppLogger.instance.error(
        'Error inesperado cargando publicaciones',
        error: e,
        stackTrace: st,
        tag: 'Seguimiento',
      );
      errorPublicaciones = 'No se pudo cargar el seguimiento';
      publicaciones = const [];
    } finally {
      cargandoPublicaciones = false;
      notifyListeners();
    }
  }

  Future<void> publicarSeguimiento() async {
    final texto = borradorController.text.trim();
    final codigos = _resolverCodigosRemision();
    if (texto.isEmpty && codigos.isEmpty) return;

    publicando = true;
    notifyListeners();

    try {
      final publicacion = PublicacionSeguimiento(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        texto: texto.isEmpty
            ? 'Remisiones: ${codigos.join(', ')}'
            : texto,
        codigosRemision: codigos,
        fecha: DateTime.now(),
      );
      await _guardarPublicacion(publicacion);
      borradorController.clear();
      remisionesAdjuntas.clear();
      await cargarPublicaciones();
    } on AppException catch (e, st) {
      AppLogger.instance.error(
        'Error guardando publicación de seguimiento',
        error: e,
        stackTrace: st,
        tag: 'Seguimiento',
      );
    } catch (e, st) {
      AppLogger.instance.error(
        'Error inesperado guardando publicación',
        error: e,
        stackTrace: st,
        tag: 'Seguimiento',
      );
    } finally {
      publicando = false;
      notifyListeners();
    }
  }

  List<String> _resolverCodigosRemision() {
    if (remisionesAdjuntas.isNotEmpty) {
      return remisionesAdjuntas.map((r) => r.codigoRemision).toList();
    }
    // Fix: en Detalles la publicación pertenece a la remisión abierta.
    if (esContextoRemision) {
      return [codigoRemisionContexto!];
    }
    return const [];
  }

  void adjuntarDesdeGaleriaPendiente() {
    AppLogger.instance.info(
      'Adjuntar desde galería aún no implementado',
      tag: 'Seguimiento',
    );
  }

  void adjuntarDesdeCamaraPendiente() {
    AppLogger.instance.info(
      'Adjuntar desde cámara aún no implementado',
      tag: 'Seguimiento',
    );
  }

  Future<void> cargarRemisionesParaAdjuntar() async {
    cargandoRemisiones = true;
    errorRemisiones = null;
    notifyListeners();

    try {
      remisionesParaAdjuntar = await _cargarRemisiones();
    } on AppException catch (e, st) {
      AppLogger.instance.error(
        'Error cargando remisiones para adjuntar',
        error: e,
        stackTrace: st,
        tag: 'Seguimiento',
      );
      errorRemisiones = 'No se pudieron cargar las remisiones';
      remisionesParaAdjuntar = const [];
    } catch (e, st) {
      AppLogger.instance.error(
        'Error inesperado cargando remisiones para adjuntar',
        error: e,
        stackTrace: st,
        tag: 'Seguimiento',
      );
      errorRemisiones = 'No se pudieron cargar las remisiones';
      remisionesParaAdjuntar = const [];
    } finally {
      cargandoRemisiones = false;
      notifyListeners();
    }
  }

  // Fix: permitir varias remisiones adjuntas; al entrar a cada una se ve el mismo post.
  void seleccionarRemisionAdjunta(Remision remision) {
    final yaEsta = remisionesAdjuntas.any(
      (r) => r.codigoRemision == remision.codigoRemision,
    );
    if (yaEsta) return;
    remisionesAdjuntas.add(remision);
    notifyListeners();
  }

  void quitarRemisionAdjunta(Remision remision) {
    remisionesAdjuntas.removeWhere(
      (r) => r.codigoRemision == remision.codigoRemision,
    );
    notifyListeners();
  }

  @override
  void dispose() {
    borradorController.dispose();
    listScrollController.dispose();
    super.dispose();
  }
}
