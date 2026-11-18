import 'package:skala/application/etiquetas/buscar_etiqueta_por_codigo.dart';
import 'package:skala/application/piezas/pieza_recibida_localmente.dart';
import 'package:skala/core/auth/auth_session_store.dart';
import 'package:skala/core/auth/ensure_remote_session.dart';
import 'package:skala/core/di/core_singletons_composition.dart';
import 'package:skala/core/di/network_composition.dart';
import 'package:skala/core/di/piezas_composition.dart';
import 'package:skala/core/network/authorized_request.dart';
import 'package:skala/data/auth/etiqueta/datasources/etiqueta_local_datasource.dart';
import 'package:skala/data/auth/etiqueta/datasources/etiqueta_remote_datasource.dart';
import 'package:skala/data/auth/etiqueta/repositories/etiqueta_repository_impl.dart';
import 'package:skala/data/local/app_database.dart';
import 'package:skala/presentation/controller/scaner_controller.dart';

/// Fix: DI del escáner (etiqueta API) fuera de app_composition para ≤300 líneas.
ScanerController createScanerControllerWired({
  required AuthSessionStore sessionStore,
  required EnsureRemoteSession ensureSession,
  required AppDatabase database,
}) {
  // Fix: renovación de token + reintento ante 401 (AuthorizedRequest).
  final remote = EtiquetaRemoteDatasource(
    authorized: AuthorizedRequest(sessionStore, ensureSession),
  );
  // Fix: cache SQLite del escaneo; sin red cae al último escaneo guardado.
  final local = EtiquetaLocalDatasource(database);
  final repository = EtiquetaRepositoryImpl(
    remote,
    ensureSession,
    local: local,
    offline: offlineModeStore,
    network: networkStatus,
  );
  final buscarEtiqueta = BuscarEtiquetaPorCodigoUseCase(repository);
  return ScanerController(
    buscarEtiqueta,
    createBuscarPiezaEscaneadaUseCase(),
    // Fix: recibido del escáner pendiente de firma (SQLite).
    PiezaRecibidaLocalmenteUseCase(recepcionRemisionRepository),
  );
}
