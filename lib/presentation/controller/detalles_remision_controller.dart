import 'package:flutter/foundation.dart';
import 'package:skala/application/detalle_remision/cargar_detalle_remision_general.dart';
import 'package:skala/application/detalle_remision/cargar_detalles_remision_detalles.dart';
import 'package:skala/application/firma/obtener_firma.dart';
import 'package:skala/application/firma/obtener_siguiente_firma.dart';
import 'package:skala/application/remisiones/obtener_estado_remision.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/error/error_mapper.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domain/entities/detalles_remision/detalles_remision_detalles.dart';
import 'package:skala/domain/entities/detalles_remision/detalles_remision_general.dart';
import 'package:skala/domain/entities/firma_digital.dart';
import 'package:skala/domain/entities/tipo_firma_remision.dart';
import 'package:skala/domain/services/firma_remision_reglas.dart';

class InfoEstucturaController extends ChangeNotifier {
  InfoEstucturaController(
    this._cargarDetalleRemisionGeneral,
    this._cargarDetallesRemisionDetalles,
    this._obtenerFirma,
    this._getNextSignatureSlot,
    this._obtenerEstadoRemision,
  );
  bool busyGeneral = false;
  bool busyDetalles = false;
  // Fix: mensaje cuando falla carga / no hay detalle en SQLite.
  String? errorMessage;

  // Fix: API devuelve un encabezado; ya no es lista mock.
  DetalleRemisionGeneral? detalleRemisionGeneral;
  List<DetallesRemisionDetalles>? detallesRemisionDetalles;
  FirmaDigital? firmaTransportado;
  FirmaDigital? firmaRecibida;

  final CargarDetalleRemisionGeneral _cargarDetalleRemisionGeneral;
  final CargarDetallesRemisionDetalles _cargarDetallesRemisionDetalles;
  final ObtenerFirmaUseCase _obtenerFirma;
  final ObtenerSiguienteFirmaUseCase _getNextSignatureSlot;
  final ObtenerEstadoRemisionUseCase _obtenerEstadoRemision;

  // Fix: estado leído del backend (null = aún no leído; la UI usa el de la
  // remisión de la ruta). Se refresca tras cada firma y la recepción.
  int? estadoRemision;
  String _estadoCodigoRemision = '';
  String _estadoConsecutivoObra = '';

  Future<void> cargarEstado({
    required String codigoRemision,
    required String consecutivoObra,
  }) {
    _estadoCodigoRemision = codigoRemision;
    _estadoConsecutivoObra = consecutivoObra;
    return refrescarEstado();
  }

  Future<void> refrescarEstado() async {
    if (_estadoCodigoRemision.isEmpty) return;
    final estado = await _obtenerEstadoRemision(
      codigoRemision: _estadoCodigoRemision,
      consecutivoObra: _estadoConsecutivoObra,
    );
    if (_disposed || estado == null || estado == estadoRemision) return;
    estadoRemision = estado;
    notifyListeners();
  }

  // Fix: la consulta del estado puede terminar después de salir del detalle.
  bool _disposed = false;

  bool isReceptionClosed({required int remisionStatus}) =>
      FirmaRemisionReglas.recepcionCerrada(
        tieneRecibido: firmaRecibida != null,
        estadoRemision: remisionStatus,
      );

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  TipoFirmaRemision? get siguienteTipoFirma => _getNextSignatureSlot(
    hasTransportado: firmaTransportado != null,
    hasRecibido: firmaRecibida != null,
  );

  Future<void> cargarInfoEstructura({required String consecutivo}) async {
    busyGeneral = true;
    errorMessage = null;
    notifyListeners();
    try {
      detalleRemisionGeneral = await _cargarDetalleRemisionGeneral(
        consecutivo: consecutivo,
      );
      _applyFirmasFromGeneral(detalleRemisionGeneral);
    } on AppException catch (e, st) {
      AppLogger.instance.error(
        'Error cargando información de la estructura',
        error: e,
        stackTrace: st,
        tag: 'DetalleRemision',
      );
      errorMessage = ErrorMapper.toUserMessage(e);
    } catch (e, st) {
      AppLogger.instance.error(
        'Error inesperado cargando información de la estructura',
        error: e,
        stackTrace: st,
        tag: 'DetalleRemision',
      );
      errorMessage = ErrorMapper.fromObject(e);
    } finally {
      busyGeneral = false;
      notifyListeners();
    }
  }

  Future<void> cargarDetallesRemisionDetalles({
    required String consecutivo,
  }) async {
    busyDetalles = true;
    notifyListeners();
    try {
      detallesRemisionDetalles = await _cargarDetallesRemisionDetalles(
        consecutivo: consecutivo,
      );
    } on AppException catch (e, st) {
      AppLogger.instance.error(
        'Error cargando detalles de la remisión',
        error: e,
        stackTrace: st,
        tag: 'DetalleRemision',
      );
    } finally {
      busyDetalles = false;
      notifyListeners();
    }
  }

  // Fix: lee firmas de sesión (memoria); no hay cache persistente entre arranques.
  Future<void> cargarFirmaLocal() async {
    try {
      final localTransportado = await _obtenerFirma(
        TipoFirmaRemision.transportadoPor,
      );
      final localRecibida = await _obtenerFirma(TipoFirmaRemision.recibidoPor);
      // Fix: sesión gana; si no hay, conservar/usar las del GET.
      firmaTransportado = localTransportado ?? firmaTransportado;
      firmaRecibida = localRecibida ?? firmaRecibida;
      _applyFirmasFromGeneral(detalleRemisionGeneral);
      AppLogger.instance.info(
        'Firmas: transportado=${firmaTransportado != null}, '
        'recibido=${firmaRecibida != null}',
        tag: 'Firma',
      );
    } on AppException catch (e, st) {
      AppLogger.instance.error(
        'Error cargando firmas locales',
        error: e,
        stackTrace: st,
        tag: 'Firma',
      );
    } finally {
      notifyListeners();
    }
  }

  void _applyFirmasFromGeneral(DetalleRemisionGeneral? general) {
    if (general == null) return;
    firmaTransportado ??= general.firmaTransportado;
    firmaRecibida ??= general.firmaRecibida;
  }
}
