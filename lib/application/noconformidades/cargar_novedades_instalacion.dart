import 'package:skala/application/remisiones/cargar_remisiones.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domain/entities/noconformidad/novedad_instalacion.dart';
import 'package:skala/domain/repositories/novedad_instalacion_repository.dart';

// Fix: `incomplete` = el backend cortó por límite de peticiones (429) y no
// había cache para alguna remisión; se muestra lo cargado y un aviso.
class NovedadesInstalacionResult {
  const NovedadesInstalacionResult(this.items, {this.incomplete = false});

  final List<NovedadInstalacion> items;
  final bool incomplete;
}

/// Fix: NC del backend para el tab (remisión u obra). El endpoint filtra por
/// codigo_remision: en la remisión es 1 petición y en la obra 1 por remisión
/// (antes 1 por cada OP de cada remisión, ≈70+ → 429 del backend).
class CargarNovedadesInstalacionUseCase {
  CargarNovedadesInstalacionUseCase(
    this._repository,
    this._cargarRemisiones, {
    AppLogger? logger,
  }) : _logger = logger ?? AppLogger.instance;

  static const _tag = 'Noconformidad';
  // Fix: de a 3 remisiones para no saturar el backend; se detiene ante un 429.
  static const _maxConcurrent = 3;
  static const _rateLimitedStatus = 429;

  final NovedadInstalacionRepository _repository;
  final CargarRemisionesUseCase _cargarRemisiones;
  final AppLogger _logger;

  Future<NovedadesInstalacionResult> call({
    String? codigoRemision,
    String? consecutivoObra,
  }) async {
    final remisionCodes = await _remisionCodes(
      remisionCode: codigoRemision?.trim() ?? '',
      obraCode: consecutivoObra?.trim() ?? '',
    );

    final byCode = <int, NovedadInstalacion>{};
    // Fix: remisiones consultadas donde apareció cada NC (respaldo si el
    // backend no devuelve `remisiones`).
    final foundIn = <int, Set<String>>{};
    void collect(String remisionCode, List<NovedadInstalacion> list) {
      for (final novedad in list) {
        // Fix: sin duplicados por código (una NC puede estar en varias).
        byCode[novedad.code] = novedad;
        foundIn.putIfAbsent(novedad.code, () => <String>{}).add(remisionCode);
      }
    }

    var incomplete = false;
    var next = 0;
    while (next < remisionCodes.length && !incomplete) {
      final chunk = remisionCodes.skip(next).take(_maxConcurrent).toList();
      next += chunk.length;
      final results = await Future.wait(chunk.map(_novedadesOrNull));
      for (var i = 0; i < chunk.length; i++) {
        final list = results[i];
        if (list == null) {
          incomplete = true;
          continue;
        }
        collect(chunk[i], list);
      }
    }

    // Fix: tras un 429 no se consulta más el backend; las remisiones que
    // faltaban se leen de la cache en vez de quedar vacías.
    for (final remisionCode in remisionCodes.skip(next)) {
      collect(remisionCode, await _cachedOrEmpty(remisionCode));
    }

    _logger.info(
      'NC: ${remisionCodes.length} remisiones, ${byCode.length} encontradas'
      '${incomplete ? ' (cortado por 429)' : ''}',
      tag: _tag,
    );

    // Fix: de la más reciente a la más antigua.
    final items =
        byCode.values
            .map((n) => n.withRemisions(foundIn[n.code] ?? const <String>{}))
            .toList()
          ..sort((a, b) {
            final fa = a.date, fb = b.date;
            if (fa == null || fb == null) return b.code.compareTo(a.code);
            return fb.compareTo(fa);
          });
    return NovedadesInstalacionResult(items, incomplete: incomplete);
  }

  Future<List<String>> _remisionCodes({
    required String remisionCode,
    required String obraCode,
  }) async {
    if (remisionCode.isNotEmpty) return [remisionCode];
    if (obraCode.isEmpty) return const [];
    final remisiones = await _cargarRemisiones(consecutivoObra: obraCode);
    return remisiones
        .map((r) => r.codigoRemision.trim())
        .where((code) => code.isNotEmpty)
        .toSet()
        .toList();
  }

  /// `null` = 429 sin cache (hay que dejar de consultar); lista vacía = otro
  /// error (ej. 500 del backend en esa remisión), se omite y se sigue.
  Future<List<NovedadInstalacion>?> _novedadesOrNull(
    String remisionCode,
  ) async {
    try {
      return await _repository.fetchByRemision(remisionCode);
    } on NetworkException catch (e) {
      if (e.cause == _rateLimitedStatus) return null;
      _logger.warning(
        'NC de la remisión $remisionCode omitidas: $e',
        tag: _tag,
      );
      return const [];
    } on AppException catch (e) {
      _logger.warning(
        'NC de la remisión $remisionCode omitidas: $e',
        tag: _tag,
      );
      return const [];
    }
  }

  Future<List<NovedadInstalacion>> _cachedOrEmpty(String remisionCode) async {
    try {
      return await _repository.fetchCachedByRemision(remisionCode);
    } on AppException catch (e) {
      _logger.warning(
        'Cache NC de la remisión $remisionCode no leída: $e',
        tag: _tag,
      );
      return const [];
    }
  }
}
