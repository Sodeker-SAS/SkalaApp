import 'package:skala/application/sync/sincronizar_cache_lectura.dart';
import 'package:skala/core/di/core_singletons_composition.dart';
import 'package:skala/core/di/network_composition.dart';
import 'package:skala/data/obras/datasources/obras_local_datasource.dart';
import 'package:skala/data/obras/datasources/obras_remote_datasource.dart';
import 'package:skala/data/obras/repositories/obra_repository_impl.dart';

SincronizarCacheLectura createSincronizarCacheLectura() {
  final obrasRemote = ObrasRemoteDatasource(sessionStore: authSessionStore);
  final obrasLocal = ObrasLocalDatasource(appDatabase);
  final obrasRepo = ObrasRepositoryImpl(
    obrasRemote,
    obrasLocal,
    offlineModeStore,
    networkStatus,
    ensureRemoteSession,
  );
  // Fix: menú solo sync obras; remisiones/detalle al abrir listado (protege API).
  return SincronizarCacheLectura(
    obras: obrasRepo,
    network: networkStatus,
    ensureSession: ensureRemoteSession,
  );
}

// Fix: arranque del monitor + flush; app_go no toca AuthSessionStore directo.
Future<void> startAppConnectivity() {
  return startConnectivityMonitoring(
    sessionStore: authSessionStore,
    ensureSession: ensureRemoteSession,
  );
}
