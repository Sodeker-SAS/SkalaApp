import 'package:skala/data/obras/detalles_remision/remision_detalle_fetch_cache.dart';
import 'package:skala/domian/entities/detalles_remision/detalles_remision_detalles.dart';
import 'package:skala/domian/repositories/detalles_remision/detalles_remision_detalles_repository.dart';

class DetallesRemisionDetallesRepositoryImpl
    implements DetallesRemisionDetallesRepository {
  DetallesRemisionDetallesRepositoryImpl(this._cache);

  final RemisionDetalleFetchCache _cache;

  @override
  Future<List<DetallesRemisionDetalles>> fetchDetalleRemisionDetalles({
    required String consecutivo,
  }) async {
    final mapped = await _cache.get(consecutivo);
    return mapped.detalles;
  }

  @override
  Future<List<DetallesRemisionDetalles>> fetchDetalleRemisionDetallesCacheados() async {
    return _cache.lastOrNull?.detalles ?? const [];
  }

  @override
  Future<DetallesRemisionDetalles?> obtenerPorOp(String op) async {
    // Fix: NC busca OP en el último detalle cargado; sin cache no hay API por OP aún.
    final detalles = _cache.lastOrNull?.detalles;
    if (detalles == null) return null;
    for (final d in detalles) {
      if (d.op == op) return d;
    }
    return null;
  }
}
