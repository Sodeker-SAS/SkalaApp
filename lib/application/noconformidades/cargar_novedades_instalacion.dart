import 'package:skala/application/detalle_remision/cargar_detalles_remision_detalles.dart';
import 'package:skala/application/remisiones/cargar_remisiones.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domain/entities/detalles_remision/detalles_remision_detalles.dart';
import 'package:skala/domain/entities/noconformidad/novedad_instalacion.dart';
import 'package:skala/domain/repositories/novedad_instalacion_repository.dart';

// Fix: `incomplete` = el backend cortó por límite de peticiones (429);
// se muestra lo que alcanzó a cargar y un aviso para reintentar.
class NovedadesInstalacionResult {
  const NovedadesInstalacionResult(
    this.items, {
    this.incomplete = false,
    this.remisionesByOrder = const {},
  });

  final List<NovedadInstalacion> items;
  final bool incomplete;
  // Fix: remisiones de la consulta donde aparece cada OP; el backend no
  // guarda la remisión en la NC (si la OP está en varias, van todas).
  final Map<String, List<String>> remisionesByOrder;
}

/// Fix: NC del backend para el tab (remisión u obra). El endpoint filtra solo
/// por orden_produccion: se consultan todas las OP de la remisión (o de todas
/// las remisiones de la obra), así una NC aparece en ambos tabs sin importar
/// desde dónde se cargó.
class CargarNovedadesInstalacionUseCase {
  CargarNovedadesInstalacionUseCase(
    this._repository,
    this._cargarRemisiones,
    this._cargarDetalles, {
    AppLogger? logger,
  }) : _logger = logger ?? AppLogger.instance;

  static const _tag = 'Noconformidad';
  // Fix: antes todas las OP a la vez (≈70 en una obra) → 429/500 del backend
  // y el resto de la app bloqueada; ahora de a 3 y se detiene ante un 429.
  static const _maxConcurrent = 3;
  static const _rateLimitedStatus = 429;

  final NovedadInstalacionRepository _repository;
  final CargarRemisionesUseCase _cargarRemisiones;
  final CargarDetallesRemisionDetalles _cargarDetalles;
  final AppLogger _logger;

  Future<NovedadesInstalacionResult> call({
    String? codigoRemision,
    String? consecutivoObra,
  }) async {
    final remisionesByOrder = await _remisionesByOrder(
      codigoRemision: codigoRemision?.trim() ?? '',
      consecutivoObra: consecutivoObra?.trim() ?? '',
    );
    final ops = remisionesByOrder.keys.toSet();

    final byCode = <int, NovedadInstalacion>{};
    var incomplete = false;
    for (final chunk in _chunks(ops.toList())) {
      final results = await Future.wait(chunk.map(_novedadesOrNull));
      for (final list in results) {
        if (list == null) {
          incomplete = true;
          continue;
        }
        // Fix: sin duplicados por código.
        for (final novedad in list) {
          byCode[novedad.code] = novedad;
        }
      }
      if (incomplete) break;
    }
    _logger.info(
      'NC: ${ops.length} OP, ${byCode.length} encontradas'
      '${incomplete ? ' (cortado por 429)' : ''}',
      tag: _tag,
    );

    // Fix: de la más reciente a la más antigua.
    final items = byCode.values.toList()
      ..sort((a, b) {
        final fa = a.date, fb = b.date;
        if (fa == null || fb == null) return b.code.compareTo(a.code);
        return fb.compareTo(fa);
      });
    return NovedadesInstalacionResult(
      items,
      incomplete: incomplete,
      remisionesByOrder: {
        for (final entry in remisionesByOrder.entries)
          entry.key: entry.value.toList()..sort(),
      },
    );
  }

  Future<Map<String, Set<String>>> _remisionesByOrder({
    required String codigoRemision,
    required String consecutivoObra,
  }) async {
    final remisiones = codigoRemision.isNotEmpty
        ? [codigoRemision]
        : consecutivoObra.isEmpty
        ? const <String>[]
        : (await _cargarRemisiones(
            consecutivoObra: consecutivoObra,
          )).map((r) => r.codigoRemision).toList();

    final byOrder = <String, Set<String>>{};
    for (final chunk in _chunks(remisiones)) {
      final detalles = await Future.wait(chunk.map(_detallesOrEmpty));
      for (var i = 0; i < chunk.length; i++) {
        for (final item in detalles[i]) {
          final op = item.op.trim();
          if (op.isEmpty) continue;
          byOrder.putIfAbsent(op, () => <String>{}).add(chunk[i]);
        }
      }
    }
    return byOrder;
  }

  Iterable<List<String>> _chunks(List<String> values) sync* {
    for (var i = 0; i < values.length; i += _maxConcurrent) {
      yield values.skip(i).take(_maxConcurrent).toList();
    }
  }

  // Fix: una remisión que falla no deja vacío el resto del tab.
  Future<List<DetallesRemisionDetalles>> _detallesOrEmpty(String codigo) async {
    try {
      return await _cargarDetalles(consecutivo: codigo);
    } on AppException catch (e) {
      _logger.warning('OPs de la remisión $codigo omitidas: $e', tag: _tag);
      return const [];
    }
  }

  /// `null` = 429 (hay que dejar de consultar); lista vacía = otro error
  /// (ej. 500 del backend en esa OP), se omite y se sigue.
  Future<List<NovedadInstalacion>?> _novedadesOrNull(String op) async {
    try {
      return await _repository.fetchByProductionOrder(op);
    } on NetworkException catch (e) {
      if (e.cause == _rateLimitedStatus) return null;
      _logger.warning('NC de la OP $op omitidas: $e', tag: _tag);
      return const [];
    } on AppException catch (e) {
      _logger.warning('NC de la OP $op omitidas: $e', tag: _tag);
      return const [];
    }
  }
}
