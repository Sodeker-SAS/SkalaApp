import 'package:flutter/foundation.dart';
import 'package:skala/application/noconformidades/cargar_adjuntos_novedad.dart';
import 'package:skala/application/noconformidades/cargar_novedades_instalacion.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/error/error_mapper.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domain/entities/noconformidad/novedad_instalacion.dart';
import 'package:skala/domain/entities/seguimiento/seguimiento_adjunto.dart';

// Fix: estado del listado de NC del backend (tab de la remisión o de la obra);
// el registro y las pendientes de envío siguen en NoconformidadesController.
class NovedadesInstalacionController extends ChangeNotifier {
  NovedadesInstalacionController(
    this._cargarNovedades,
    this._cargarAdjuntos, {
    this.codigoRemision,
    this.consecutivoObra,
  });

  final CargarNovedadesInstalacionUseCase _cargarNovedades;
  final CargarAdjuntosNovedadUseCase _cargarAdjuntos;
  final String? codigoRemision;
  final String? consecutivoObra;

  List<NovedadInstalacion> items = const [];
  bool cargando = false;
  String? errorMessage;
  // Fix: el backend cortó por 429; la UI avisa y permite reintentar.
  bool incompleto = false;
  bool _disposed = false;
  // Fix: si se recarga con una carga en curso, solo la última aplica (una
  // carga vieja iniciada durante el envío de una NC pisaba la lista nueva).
  int _loadId = 0;
  Map<String, List<String>> _remisionesByOrder = const {};

  // Fix: en el tab de la obra se muestra la remisión de cada NC.
  bool get showRemision => (codigoRemision?.trim() ?? '').isEmpty;

  List<String> remisionesDe(String productionOrder) =>
      _remisionesByOrder[productionOrder.trim()] ?? const [];

  // Fix: fotos ya cargadas por NC; al recrear la tarjeta (scroll, recarga)
  // no se vuelven a pedir (antes aparecían y luego desaparecían por 429).
  final Map<int, List<SeguimientoAdjunto>> _adjuntosPorNc = {};

  List<SeguimientoAdjunto>? adjuntosEnCache(int novedadCode) =>
      _adjuntosPorNc[novedadCode];

  Future<void> cargar() async {
    final loadId = ++_loadId;
    cargando = true;
    errorMessage = null;
    _notify();
    try {
      final result = await _cargarNovedades(
        codigoRemision: codigoRemision,
        consecutivoObra: consecutivoObra,
      );
      if (loadId != _loadId) return;
      items = result.items;
      incompleto = result.incomplete;
      _remisionesByOrder = result.remisionesByOrder;
    } on AppException catch (e, st) {
      if (loadId != _loadId) return;
      AppLogger.instance.error(
        'Error cargando no conformidades del backend',
        error: e,
        stackTrace: st,
        tag: 'Noconformidades',
      );
      errorMessage = ErrorMapper.toUserMessage(e);
    } finally {
      if (loadId == _loadId) {
        cargando = false;
        _notify();
      }
    }
  }

  /// Lanza [AppException] si falla, para que la tarjeta ofrezca reintentar;
  /// solo se guarda en caché lo que cargó bien.
  Future<List<SeguimientoAdjunto>> cargarAdjuntos(int novedadCode) async {
    final cached = _adjuntosPorNc[novedadCode];
    if (cached != null) return cached;
    try {
      final adjuntos = await _cargarAdjuntos(novedadCode);
      _adjuntosPorNc[novedadCode] = adjuntos;
      return adjuntos;
    } on AppException catch (e) {
      AppLogger.instance.warning(
        'Adjuntos de la NC $novedadCode no cargados: $e',
        tag: 'Noconformidades',
      );
      rethrow;
    }
  }

  // Fix: la carga (varias OP) puede terminar tras salir del tab.
  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
