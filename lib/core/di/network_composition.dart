import 'package:skala/application/sync/flush_pending_sync.dart';
import 'package:skala/core/auth/auth_session_store.dart';
import 'package:skala/core/auth/ensure_remote_session.dart';
import 'package:skala/core/network/connectivity_monitor.dart';
import 'package:skala/core/network/network_status.dart';
import 'package:skala/core/network/offline_mode_store.dart';
import 'package:skala/data/auth/etiqueta/datasources/etiqueta_remote_datasource.dart';
import 'package:skala/data/auth/etiqueta/repositories/etiqueta_repository_impl.dart';
import 'package:skala/data/firma/datasources/firma_local_datasource.dart';
import 'package:skala/data/firma/datasources/firma_remote_datasource.dart';
import 'package:skala/data/firma/repositories/firma_repository_impl.dart';
import 'package:skala/data/instalacion/datasources/instalacion_local_datasource.dart';
import 'package:skala/data/instalacion/repositories/instalacion_repository_impl.dart';
import 'package:skala/data/obras/datasources/recepcion_local_datasource.dart';
import 'package:skala/data/obras/datasources/recepcion_remote_datasource.dart';
import 'package:skala/data/obras/repositories/recepcion_remision_repository_impl.dart';
import 'package:skala/data/sync/pending_sync_local_datasource.dart';
import 'package:skala/data/sync/pending_sync_repository_impl.dart';
import 'package:skala/domian/repositories/pending_sync_repository.dart';

// Fix: DI de red/cola offline fuera de app_composition (≤300 líneas).
final offlineModeStore = OfflineModeStore();
final networkStatus = NetworkStatus();

// Fix: mismo local para envío UI y flush (marcar sincronizado al reenviar).
final recepcionLocalDatasource = RecepcionLocalDatasource();

final _pendingSyncLocal = PendingSyncLocalDatasource();
final PendingSyncRepository pendingSyncRepository = PendingSyncRepositoryImpl(
  _pendingSyncLocal,
  offlineModeStore,
);

FlushPendingSync createFlushPendingSync({
  required AuthSessionStore sessionStore,
  required EnsureRemoteSession ensureSession,
}) {
  // Fix: flush usa remoto directo (sin network/pending → no re-encola).
  final recepcionRemote = RecepcionRemoteDatasource(sessionStore: sessionStore);
  final recepcion = RecepcionRemisionRepositoryImpl(
    recepcionRemote,
    local: recepcionLocalDatasource,
  );
  final etiquetaRemote = EtiquetaRemoteDatasource(sessionStore: sessionStore);
  final etiqueta = EtiquetaRepositoryImpl(etiquetaRemote, ensureSession);
  // Fix: P1-2 auditoría — flush también reintenta firmas encoladas sin red.
  final firmaRemote = FirmaRemoteDatasource(sessionStore: sessionStore);
  final firma = FirmaRepositoryImpl(FirmaLocalDatasource(), firmaRemote);
  // Fix: flush marca sincronizado en instalación tras reenviar el % en cola.
  final instalacion = InstalacionRepositoryImpl(InstalacionLocalDatasource());
  return FlushPendingSync(
    pending: pendingSyncRepository,
    recepcion: recepcion,
    etiqueta: etiqueta,
    firma: firma,
    instalacion: instalacion,
  );
}

Future<void> startConnectivityMonitoring({
  required AuthSessionStore sessionStore,
  required EnsureRemoteSession ensureSession,
}) async {
  await pendingSyncRepository.count();
  final flush = createFlushPendingSync(
    sessionStore: sessionStore,
    ensureSession: ensureSession,
  );
  final monitor = ConnectivityMonitor(
    network: networkStatus,
    offlineStore: offlineModeStore,
    onBecameOnline: () async {
      await flush();
    },
  );
  await monitor.start();
}
