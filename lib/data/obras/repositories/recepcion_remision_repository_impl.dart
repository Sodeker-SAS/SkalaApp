import 'package:skala/data/obras/datasources/recepcion_remote_datasource.dart';
import 'package:skala/domian/entities/etiqueta_recepcion.dart';
import 'package:skala/domian/repositories/recepcion_remision_repository.dart';

class RecepcionRemisionRepositoryImpl implements RecepcionRemisionRepository {
  RecepcionRemisionRepositoryImpl(this._remoteDatasource);

  final RecepcionRemoteDatasource _remoteDatasource;

  @override
  Future<void> enviarRecepcion({
    required String codigoRemision,
    required List<EtiquetaRecepcion> etiquetas,
  }) {
    return _remoteDatasource.enviarRecepcion(
      codigoRemision: codigoRemision,
      etiquetas: etiquetas,
    );
  }
}
