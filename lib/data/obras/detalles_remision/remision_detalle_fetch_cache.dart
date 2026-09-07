import 'package:skala/data/obras/datasources/remision_detalle_remote_datasource.dart';
import 'package:skala/data/obras/mappers/remision_detalle_mapper.dart';

/// Fix: GENERAL y DETALLES comparten un GET; sin esto se duplica la red.
class RemisionDetalleFetchCache {
  RemisionDetalleFetchCache(this._remote);

  final RemisionDetalleRemoteDatasource _remote;

  String? _consecutivo;
  RemisionDetalleMapped? _mapped;

  Future<RemisionDetalleMapped> get(String consecutivo) async {
    final codigo = consecutivo.trim();
    if (_mapped != null && _consecutivo == codigo) {
      return _mapped!;
    }
    _mapped = await _remote.fetchDetalle(consecutivo: codigo);
    _consecutivo = codigo;
    return _mapped!;
  }

  RemisionDetalleMapped? get lastOrNull => _mapped;

  void clear() {
    _consecutivo = null;
    _mapped = null;
  }
}
