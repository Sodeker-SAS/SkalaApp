import 'package:skala/application/sync/sincronizar_cache_lectura.dart';
import 'package:skala/core/di/core_singletons_composition.dart';
import 'package:skala/core/di/network_composition.dart';
import 'package:skala/core/logging/app_logger.dart';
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

  return SincronizarCacheLectura(
    obras: obrasRepo,
    network: networkStatus,
    ensureSession: ensureRemoteSession,
  );
}

Future<void> startAppConnectivity() {
  return startConnectivityMonitoring(
    sessionStore: authSessionStore,
    ensureSession: ensureRemoteSession,
  );
}

Future<int> flushPendingSyncNow() async {
  try {
    final flush = createFlushPendingSync(
      sessionStore: authSessionStore,
      ensureSession: ensureRemoteSession,
    );
    return await flush();
  } catch (e, st) {
    AppLogger.instance.warning(
      'Flush al reanudar app falló: $e',
      tag: 'PendingSync',
    );
    AppLogger.instance.error(
      'Flush on resume',
      error: e,
      stackTrace: st,
      tag: 'PendingSync',
    );
    return 0;
  }
}
