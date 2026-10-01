import 'package:flutter/foundation.dart';
import 'package:skala/application/detalle_remision/cargar_detalles_remision_detalles.dart';
import 'package:skala/application/noconformidades/buscar_noconformidad_por_codigo.dart';
import 'package:skala/application/noconformidades/cargar_noconformidades.dart';
import 'package:skala/application/noconformidades/enviar_noconformidad.dart';
import 'package:skala/application/remisiones/cargar_remisiones.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/error/error_mapper.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domain/entities/detalles_remision/detalles_remision_detalles.dart';
import 'package:skala/domain/entities/noconformidad/noconformidad.dart';
import 'package:skala/domain/entities/remision.dart';

// Refactor: estado de listado; sin datos mock ni ImagePicker aquí.
class NoconformidadesController extends ChangeNotifier {
  NoconformidadesController(
    this._cargarNoconformidades,
    this._buscarPorCodigo,
    this._cargarDetalles,
    this._cargarRemisiones,
    this._enviarNoconformidad, {
    this.codigoRemision,
    this.consecutivoObra,
  });

  final CargarNoconformidadesUseCase _cargarNoconformidades;
  final BuscarNoconformidadPorCodigoUseCase _buscarPorCodigo;
  final CargarDetallesRemisionDetalles _cargarDetalles;
  final CargarRemisionesUseCase _cargarRemisiones;
  final EnviarNoconformidadUseCase _enviarNoconformidad;
  final String? codigoRemision;
  final String? consecutivoObra;
  List<Noconformidad> items = const [];
  bool cargando = false;
  String? errorMessage;
  // Fix: solo aplica la última carga (ver NovedadesInstalacionController).
  int _loadId = 0;

  Future<void> cargar() async {
    final loadId = ++_loadId;
    cargando = true;
    errorMessage = null;
    notifyListeners();

    try {
      final loaded = await _cargarNoconformidades(
        codigoRemision: codigoRemision,
        consecutivoObra: consecutivoObra,
      );
      if (loadId != _loadId) return;
      items = loaded;
    } on AppException catch (e, st) {
      if (loadId != _loadId) return;
      AppLogger.instance.error(
        'Error cargando no-conformidades',
        error: e,
        stackTrace: st,
        tag: 'Noconformidades',
      );
      errorMessage = ErrorMapper.toUserMessage(e);
      items = const [];
    } catch (e, st) {
      if (loadId != _loadId) return;
      AppLogger.instance.error(
        'Error inesperado cargando no-conformidades',
        error: e,
        stackTrace: st,
        tag: 'Noconformidades',
      );
      errorMessage = ErrorMapper.fromObject(e);
      items = const [];
    } finally {
      if (loadId == _loadId) {
        cargando = false;
        notifyListeners();
      }
    }
  }

  // Fix: solo resuelve el borrador; la UI abre la pantalla de registro.
  Future<Noconformidad?> buscarPorCodigo(String codigoEscaneado) async {
    errorMessage = null;
    notifyListeners();

    try {
      final encontrada = await _buscarPorCodigo(codigoEscaneado);
      if (encontrada == null) {
        errorMessage = 'No se encontró un detalle con ese código';
        notifyListeners();
        return null;
      }

      if (items.any((item) => item.op == encontrada.op)) {
        errorMessage = 'Esta no conformidad ya está en la lista';
        notifyListeners();
        return null;
      }

      return encontrada;
    } on AppException catch (e, st) {
      AppLogger.instance.error(
        'Error buscando no-conformidad por código',
        error: e,
        stackTrace: st,
        tag: 'Noconformidades',
      );
      errorMessage = ErrorMapper.toUserMessage(e);
      notifyListeners();
      return null;
    } catch (e, st) {
      AppLogger.instance.error(
        'Error inesperado buscando no-conformidad',
        error: e,
        stackTrace: st,
        tag: 'Noconformidades',
      );
      errorMessage = ErrorMapper.fromObject(e);
      notifyListeners();
      return null;
    }
  }

  // Fix: guarda en local y envía al backend (sin red queda en cola);
  // devuelve false si falló para que la UI muestre el error.
  Future<bool> guardar(Noconformidad registrada) async {
    // Fix: completa obra/remisión del tab para que aparezca en ambos filtros.
    final item = registrada.copyWith(
      codigoRemision: registrada.codigoRemision.isEmpty
          ? codigoRemision?.trim()
          : null,
      consecutivoObra: registrada.consecutivoObra.isEmpty
          ? consecutivoObra?.trim()
          : null,
    );
    if (items.any((e) => e.op == item.op)) {
      errorMessage = 'Esta no conformidad ya está en la lista';
      notifyListeners();
      return false;
    }
    try {
      final enviada = await _enviarNoconformidad(item);
      items = [...items, enviada];
      errorMessage = null;
      notifyListeners();
      return true;
    } on AppException catch (e, st) {
      AppLogger.instance.error(
        'Error guardando no-conformidad',
        error: e,
        stackTrace: st,
        tag: 'Noconformidades',
      );
      errorMessage = ErrorMapper.toUserMessage(e);
      notifyListeners();
      return false;
    } catch (e, st) {
      AppLogger.instance.error(
        'Error inesperado guardando no-conformidad',
        error: e,
        stackTrace: st,
        tag: 'Noconformidades',
      );
      errorMessage = ErrorMapper.fromObject(e);
      notifyListeners();
      return false;
    }
  }

  Future<List<Remision>> listarRemisionesParaRegistro() async {
    try {
      final obraCodigo = consecutivoObra?.trim() ?? '';
      if (obraCodigo.isEmpty) {
        errorMessage = 'No hay obra seleccionada.';
        notifyListeners();
        return const [];
      }

      final remisiones = await _cargarRemisiones(consecutivoObra: obraCodigo);
      errorMessage = remisiones.isEmpty
          ? 'No hay remisiones en esta obra.'
          : null;
      notifyListeners();
      return remisiones;
    } on AppException catch (e, st) {
      AppLogger.instance.error(
        'Error listando remisiones para NC',
        error: e,
        stackTrace: st,
        tag: 'Noconformidades',
      );
      errorMessage = ErrorMapper.toUserMessage(e);
      notifyListeners();
      return const [];
    } catch (e, st) {
      AppLogger.instance.error(
        'Error inesperado listando remisiones para NC',
        error: e,
        stackTrace: st,
        tag: 'Noconformidades',
      );
      errorMessage = ErrorMapper.fromObject(e);
      notifyListeners();
      return const [];
    }
  }

  // Fix: tab de la obra → OPs de todas sus remisiones sin elegir remisión;
  // guarda la remisión de cada OP para mostrarla en la lista.
  final Map<String, String> _remisionPorOp = {};

  String? remisionDeOp(DetallesRemisionDetalles item) =>
      _remisionPorOp[item.recepcionKey];

  Future<List<DetallesRemisionDetalles>> listarOpsDeObra() async {
    final remisiones = await listarRemisionesParaRegistro();
    if (remisiones.isEmpty) return const [];

    final porRemision = await Future.wait(
      remisiones.map((r) => _opsDeRemisionOrEmpty(r.codigoRemision)),
    );
    _remisionPorOp.clear();
    final opciones = <DetallesRemisionDetalles>[];
    for (var i = 0; i < remisiones.length; i++) {
      for (final item in porRemision[i]) {
        _remisionPorOp[item.recepcionKey] = remisiones[i].codigoRemision;
        opciones.add(item);
      }
    }
    errorMessage = opciones.isEmpty
        ? 'No hay OPs en las remisiones de esta obra.'
        : null;
    notifyListeners();
    return opciones;
  }

  // Fix: una remisión que falla no deja sin OPs al resto de la obra.
  Future<List<DetallesRemisionDetalles>> _opsDeRemisionOrEmpty(
    String codigo,
  ) async {
    try {
      return await _cargarDetalles(consecutivo: codigo);
    } on AppException catch (e) {
      AppLogger.instance.warning(
        'OPs de la remisión $codigo omitidas: $e',
        tag: 'Noconformidades',
      );
      return const [];
    }
  }

  Future<List<DetallesRemisionDetalles>> listarOpsDeRemision(
    String codigoRemisionSeleccionada,
  ) async {
    try {
      final codigo = codigoRemisionSeleccionada.trim();
      if (codigo.isEmpty) {
        errorMessage = 'Remisión sin consecutivo.';
        notifyListeners();
        return const [];
      }

      final opciones = await _cargarDetalles(consecutivo: codigo);
      errorMessage = opciones.isEmpty ? 'No hay OPs en esta remisión.' : null;
      notifyListeners();
      return opciones;
    } on AppException catch (e, st) {
      AppLogger.instance.error(
        'Error listando OPs de remisión para NC',
        error: e,
        stackTrace: st,
        tag: 'Noconformidades',
      );
      errorMessage = ErrorMapper.toUserMessage(e);
      notifyListeners();
      return const [];
    } catch (e, st) {
      AppLogger.instance.error(
        'Error inesperado listando OPs de remisión para NC',
        error: e,
        stackTrace: st,
        tag: 'Noconformidades',
      );
      errorMessage = ErrorMapper.fromObject(e);
      notifyListeners();
      return const [];
    }
  }
}
