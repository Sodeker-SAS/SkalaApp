import 'package:skala/data/obras/detalles_remision/remision_detalle_fetch_cache.dart';
import 'package:skala/domian/entities/detalles_remision/detalles_remision_general.dart';
import 'package:skala/domian/repositories/detalles_remision/detalles_remision_general_repository.dart';

class DetalleRemisionGeneralRepositoryImpl
    implements DetalleRemisionGeneralRepository {
  DetalleRemisionGeneralRepositoryImpl(this._cache);

  final RemisionDetalleFetchCache _cache;

  @override
  Future<DetalleRemisionGeneral> fetchDetalleRemisionGeneral({
    required String consecutivo,
  }) async {
    final mapped = await _cache.get(consecutivo);
    return mapped.general;
  }

  @override
  Future<bool> tieneDetalleLocal({required String consecutivo}) {
    return _cache.hasLocal(consecutivo);
  }
}
