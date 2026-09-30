import 'package:skala/core/auth/ensure_remote_session.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/data/piezas/datasources/piezas_remote_datasource.dart';
import 'package:skala/domain/entities/pieza_obra.dart';
import 'package:skala/domain/repositories/pieza_obra_repository.dart';

// Fix: por ahora solo en línea (sin cache SQLite).
class PiezaObraRepositoryImpl implements PiezaObraRepository {
  PiezaObraRepositoryImpl(this._remote, this._ensureSession);

  final PiezasRemoteDatasource _remote;
  final EnsureRemoteSession _ensureSession;

  @override
  Future<List<PiezaObra>> fetchPieces({
    String? obraCode,
    String? remissionCode,
    String? productionOrder,
    int? piece,
  }) async {
    if (!await _ensureSession.ensureVigenteIfNeeded()) {
      throw const AuthException(
        'Sesión no vigente. Conéctate para consultar las piezas.',
      );
    }
    return _remote.fetchPieces(
      obraCode: obraCode,
      remissionCode: remissionCode,
      productionOrder: productionOrder,
      piece: piece,
    );
  }
}
