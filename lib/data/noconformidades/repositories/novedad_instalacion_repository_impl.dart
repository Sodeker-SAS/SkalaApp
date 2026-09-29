import 'package:skala/data/noconformidades/datasources/novedad_instalacion_remote_datasource.dart';
import 'package:skala/domain/entities/noconformidad/novedad_instalacion.dart';
import 'package:skala/domain/entities/seguimiento/seguimiento_adjunto.dart';
import 'package:skala/domain/repositories/novedad_instalacion_repository.dart';

class NovedadInstalacionRepositoryImpl implements NovedadInstalacionRepository {
  NovedadInstalacionRepositoryImpl(this._remote);

  final NovedadInstalacionRemoteDatasource _remote;

  @override
  Future<List<NovedadInstalacion>> fetchByProductionOrder(
    String productionOrder,
  ) => _remote.fetchByProductionOrder(productionOrder);

  @override
  Future<List<SeguimientoAdjunto>> fetchAttachments(int novedadCode) =>
      _remote.fetchAttachments(novedadCode);
}
