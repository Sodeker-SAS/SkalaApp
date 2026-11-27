import 'package:skala/core/auth/ensure_remote_session.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/data/especificaciones/datasources/especificacion_remision_datasource.dart';
import 'package:skala/domain/entities/especificacion_remision.dart';
import 'package:skala/domain/repositories/especificacion_remision_repository.dart';

class EspecificacionRemisionRepositoryImpl
    implements EspecificacionRemisionRepository {
  EspecificacionRemisionRepositoryImpl(this._datasource, this._ensureSession);

  final EspecificacionRemisionDatasource _datasource;
  final EnsureRemoteSession _ensureSession;

  @override
  Future<List<EspecificacionRemision>> fetchSpecifications({
    String? obraCode,
    String? remissionCode,
  }) async {
    if (!await _ensureSession.ensureVigenteIfNeeded()) {
      throw const AuthException(
        'Sesión no vigente. Conéctate para consultar la especificación',
      );
    }
    return _datasource.fetchSpecifications(
      obraCode: obraCode,
      remissionCode: remissionCode,
    );
  }
}
