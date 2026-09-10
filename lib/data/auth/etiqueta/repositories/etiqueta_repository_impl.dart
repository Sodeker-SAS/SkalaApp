import 'package:skala/core/auth/ensure_remote_session.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/data/auth/etiqueta/datasources/etiqueta_remote_datasource.dart';
import 'package:skala/domian/entities/etiqueta.dart';
import 'package:skala/domian/repositories/etiqueta_repository.dart';

/// Fix: con red renueva token si hace falta; luego GET etiqueta.
class EtiquetaRepositoryImpl implements EtiquetaRepository {
  EtiquetaRepositoryImpl(this._remote, this._ensureSession);

  final EtiquetaRemoteDatasource _remote;
  final EnsureRemoteSession _ensureSession;

  @override
  Future<Etiqueta> obtenerPorCodigo(String codigo) async {
    if (!await _ensureSession.ensureVigenteIfNeeded()) {
      throw const AuthException(
        'Sesión no vigente. Conéctate para consultar la etiqueta.',
      );
    }
    return _remote.fetchByCode(codigo);
  }

  @override
  Future<void> actualizarPorcentajeInstalacion({
    required String codigo,
    required double porcentaje,
  }) async {
    // Fix: misma renovación de token que el GET antes del POST de % instalación.
    if (!await _ensureSession.ensureVigenteIfNeeded()) {
      throw const AuthException(
        'Sesión no vigente. Conéctate para enviar el porcentaje.',
      );
    }
    return _remote.actualizarPorcentajeInstalacion(
      codigo: codigo,
      porcentaje: porcentaje,
    );
  }
}
