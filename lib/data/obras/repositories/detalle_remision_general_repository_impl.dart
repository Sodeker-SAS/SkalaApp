import 'package:skala/data/obras/detalles_remision/detalle_remison_genera_datasource.dart';
import 'package:skala/domian/entities/detalles_remision/detalles_remision_general.dart';
import 'package:skala/domian/repositories/detalles_remision/detalles_remision_general_repository.dart';

class DetalleRemisionGeneralRepositoryImpl
    implements DetalleRemisionGeneralRepository {
  DetalleRemisionGeneralRepositoryImpl(this._datasource);

  final InfoEstructuraMockDatasource _datasource;

  @override
  Future<List<DetalleRemisionGeneral>> fetchDetalleRemisionGeneral() =>
      _datasource.fetchInfoEstructura();
}
