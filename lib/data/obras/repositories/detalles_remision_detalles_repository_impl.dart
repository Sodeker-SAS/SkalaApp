import 'package:skala/data/obras/detalles_remision/detalle_remision_detalles_mock_datasource.dart';
import 'package:skala/domian/entities/detalles_remision/detalles_remision_detalles.dart';
import 'package:skala/domian/repositories/detalles_remision/detalles_remision_detalles_repository.dart';

class DetallesRemisionDetallesRepositoryImpl
    implements DetallesRemisionDetallesRepository {
  DetallesRemisionDetallesRepositoryImpl(this._datasource);

  final DetalleRemisionDetallesMockDatasource _datasource;

  @override
  Future<List<DetallesRemisionDetalles>> fetchDetalleRemisionDetalles() =>
      _datasource.fetchDetalleRemisionDetalles();

  // Fix: cumple el contrato de dominio; presentation no debe tocar el mock.
  @override
  Future<DetallesRemisionDetalles?> obtenerPorOp(int op) =>
      _datasource.obtenerPorOp(op);
}
