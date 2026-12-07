import 'package:skala/core/auth/ensure_remote_session.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/data/instalacion/datasources/instalacion_pieza_remote_datasource.dart';
import 'package:skala/domain/entities/avance_instalacion_pieza.dart';
import 'package:skala/domain/repositories/instalacion_pieza_repository.dart';

class InstalacionPiezaRepositoryImpl implements InstalacionPiezaRepository {
  InstalacionPiezaRepositoryImpl(this._remote, this._ensureSession);

  final InstalacionPiezaRemoteDatasource _remote;
  final EnsureRemoteSession _ensureSession;

  @override
  Future<void> enviarAvance(AvanceInstalacionPieza avance) async {
    // Fix: misma renovación de token que el envío anterior por etiqueta.
    if (!await _ensureSession.ensureVigenteIfNeeded()) {
      throw const AuthException(
        'Sesión no vigente. Conéctate para enviar el porcentaje.',
      );
    }
    return _remote.enviarAvance(avance);
  }
}
