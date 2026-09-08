import 'package:skala/application/etiquetas/buscar_etiqueta_por_codigo.dart';
import 'package:skala/core/auth/auth_session_store.dart';
import 'package:skala/core/auth/ensure_remote_session.dart';
import 'package:skala/data/auth/etiqueta/datasources/etiqueta_remote_datasource.dart';
import 'package:skala/data/auth/etiqueta/repositories/etiqueta_repository_impl.dart';
import 'package:skala/presentation/controller/scaner_controller.dart';

/// Fix: DI del escáner (etiqueta API) fuera de app_composition para ≤300 líneas.
ScanerController createScanerControllerWired({
  required AuthSessionStore sessionStore,
  required EnsureRemoteSession ensureSession,
}) {
  final remote = EtiquetaRemoteDatasource(sessionStore: sessionStore);
  final repository = EtiquetaRepositoryImpl(remote, ensureSession);
  final buscarEtiqueta = BuscarEtiquetaPorCodigoUseCase(repository);
  return ScanerController(buscarEtiqueta);
}
