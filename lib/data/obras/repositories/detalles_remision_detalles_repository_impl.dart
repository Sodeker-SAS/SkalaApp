import 'package:skala/data/obras/detalles_remision/remision_detalle_fetch_cache.dart';
import 'package:skala/domain/entities/detalles_remision/detalles_remision_detalles.dart';
import 'package:skala/domain/repositories/detalles_remision/detalles_remision_detalles_repository.dart';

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
  Future<List<DetallesRemisionDetalles>>
  fetchDetalleRemisionDetallesCacheados() async {
    return _cache.lastOrNull?.detalles ?? const [];
  }
}
