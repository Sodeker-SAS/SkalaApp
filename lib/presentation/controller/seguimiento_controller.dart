import 'package:flutter/material.dart';
import 'package:skala/application/remisiones/cargar_remisiones.dart';
import 'package:skala/application/seguimiento/cargar_adjuntos_seguimiento.dart';
import 'package:skala/application/seguimiento/cargar_publicaciones_seguimiento.dart';
import 'package:skala/application/seguimiento/cargar_seguimientos_obra.dart';
import 'package:skala/application/seguimiento/cargar_seguimientos_remision.dart';
import 'package:skala/application/seguimiento/guardar_publicacion_seguimiento.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domain/entities/remision.dart';
import 'package:skala/domain/entities/seguimiento/publicacion_seguimiento.dart';
import 'package:skala/domain/entities/seguimiento/seguimiento_adjunto.dart';
import 'package:skala/domain/entities/seguimiento/seguimiento_image_source.dart';
import 'package:skala/domain/entities/seguimiento/seguimiento_obra.dart';
import 'package:skala/presentation/controller/seguimiento_remoto_feed.dart';

class SeguimientoController extends ChangeNotifier {
  SeguimientoController({
    required CargarRemisionesUseCase cargarRemisiones,
    required CargarPublicacionesSeguimientoUseCase cargarPublicaciones,
    required GuardarPublicacionSeguimientoUseCase guardarPublicacion,
    required CargarSeguimientosObraUseCase cargarSeguimientosObra,
    required CargarSeguimientosRemisionUseCase cargarSeguimientosRemision,
    required CargarAdjuntosSeguimientoUseCase cargarAdjuntosSeguimiento,
    // Fix: en tab Detalles filtra por esta remisión; null = feed standalone (todas).
    this.codigoRemisionContexto,
    // Fix: listado para adjuntar requiere consecutivo de la obra (referencia API).
    this.consecutivoObra,
  }) : _cargarRemisiones = cargarRemisiones,
       _cargarPublicaciones = cargarPublicaciones,
       _guardarPublicacion = guardarPublicacion,
       _remoteFeed = SeguimientoRemotoFeed(
         cargarPorObra: cargarSeguimientosObra,
         cargarPorRemision: cargarSeguimientosRemision,
         cargarAdjuntos: cargarAdjuntosSeguimiento,
       );

  final CargarRemisionesUseCase _cargarRemisiones;
  final CargarPublicacionesSeguimientoUseCase _cargarPublicaciones;
  final GuardarPublicacionSeguimientoUseCase _guardarPublicacion;
  final SeguimientoRemotoFeed _remoteFeed;

  final String? codigoRemisionContexto;
  final String? consecutivoObra;

  final TextEditingController borradorController = TextEditingController();
  final ScrollController listScrollController = ScrollController();

  List<PublicacionSeguimiento> publicaciones = const [];
  // Fix: seguimientos del backend de la obra o de la remisión abierta.
  List<SeguimientoObra> seguimientosRemotos = const [];
  List<Remision> remisionesParaAdjuntar = const [];
  final List<Remision> remisionesAdjuntas = [];

  // Fix: varias fotos pendientes; la cámara in-app agrega a la lista.
  final List<String> imagenesAdjuntas = [];

  final Map<String, SeguimientoImageSource> _imageSourceByPath = {};

  bool cargandoPublicaciones = false;
  bool cargandoRemisiones = false;
  bool publicando = false;
  String? errorRemisiones;
  String? errorPublicaciones;

  bool get esContextoRemision =>
      codigoRemisionContexto != null && codigoRemisionContexto!.isNotEmpty;

  String get _projectCode => consecutivoObra?.trim() ?? '';

  String get _remisionCode =>
      esContextoRemision ? codigoRemisionContexto!.trim() : '';

  // Fix: obra (sin remisión) o remisión → se muestra el listado del backend.
  bool get usaSeguimientosRemotos =>
      esContextoRemision || _projectCode.isNotEmpty;

  Future<void> cargarPublicaciones() async {
    cargandoPublicaciones = true;
    errorPublicaciones = null;
    notifyListeners();

    try {
      final locales = await _cargarPublicaciones(
        codigoRemision: codigoRemisionContexto,
      );
      if (esContextoRemision) {
        // Fix: solo pendientes publicadas en esta remisión; las enviadas ya
        // vienen del backend (?codigo_remision=) y se duplicarían.
        publicaciones = locales
            .where((p) => p.syncedAt == null && p.remisionCode == _remisionCode)
            .toList();
      } else if (usaSeguimientosRemotos) {
        publicaciones = locales
            .where(
              (p) =>
                  p.syncedAt == null &&
                  p.projectCode == _projectCode &&
                  !p.isFromRemision,
            )
            .toList();
      } else {
        publicaciones = locales;
      }
      seguimientosRemotos = usaSeguimientosRemotos
          ? await _remoteFeed.load(
              projectCode: _projectCode,
              remisionCode: _remisionCode,
            )
          : const [];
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
    final imagenes = List<String>.from(imagenesAdjuntas);
    if (texto.isEmpty && imagenes.isEmpty) return;

    publicando = true;
    notifyListeners();

    try {
      final publicacion = PublicacionSeguimiento(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        texto: texto,
        codigosRemision: codigos,
        fecha: DateTime.now(),
        rutasImagen: imagenes,
        imageSources: [
          for (final ruta in imagenes)
            _imageSourceByPath[ruta] ?? SeguimientoImageSource.gallery,
        ],
        projectCode: _projectCode,
        remisionCode: esContextoRemision ? _remisionCode : null,
      );
      await _guardarPublicacion(publicacion);
      borradorController.clear();
      remisionesAdjuntas.clear();
      imagenesAdjuntas.clear();
      _imageSourceByPath.clear();
      await cargarPublicaciones();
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

  Future<List<SeguimientoAdjunto>> cargarAdjuntos(int trackingCode) =>
      _remoteFeed.cargarAdjuntos(trackingCode);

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

  void asignarImagenAdjunta(
    String rutaLocal, {
    SeguimientoImageSource source = SeguimientoImageSource.gallery,
  }) {
    imagenesAdjuntas.add(rutaLocal);
    _imageSourceByPath[rutaLocal] = source;
    notifyListeners();
  }

  void quitarImagenAdjunta(String rutaLocal) {
    imagenesAdjuntas.remove(rutaLocal);
    _imageSourceByPath.remove(rutaLocal);
    notifyListeners();
  }

  void quitarTodasImagenesAdjuntas() {
    imagenesAdjuntas.clear();
    _imageSourceByPath.clear();
    notifyListeners();
  }

  Future<void> cargarRemisionesParaAdjuntar() async {
    cargandoRemisiones = true;
    errorRemisiones = null;
    notifyListeners();

    try {
      // Fix: '_' no es consecutivo válido; API filtra por obra.referencia.
      final obraCodigo = consecutivoObra?.trim() ?? '';
      if (obraCodigo.isEmpty) {
        errorRemisiones = 'No hay obra seleccionada';
        remisionesParaAdjuntar = const [];
        return;
      }
      remisionesParaAdjuntar = await _cargarRemisiones(
        consecutivoObra: obraCodigo,
      );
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
