import 'package:skala/application/sync/flush_pending_sync.dart';
import 'package:skala/application/sync/pending_attachment_files.dart';
import 'package:skala/core/auth/auth_session_store.dart';
import 'package:skala/core/auth/ensure_remote_session.dart';
import 'package:skala/core/di/core_singletons_composition.dart';
import 'package:skala/core/di/push_composition.dart';
import 'package:skala/core/di/noconformidades_signal_composition.dart';
import 'package:skala/core/network/authorized_request.dart';
import 'package:skala/core/network/connectivity_monitor.dart';
import 'package:skala/core/network/network_status.dart';
import 'package:skala/core/network/offline_mode_store.dart';
import 'package:skala/data/auth/etiqueta/datasources/etiqueta_remote_datasource.dart';
import 'package:skala/data/auth/etiqueta/repositories/etiqueta_repository_impl.dart';
import 'package:skala/data/firma/datasources/firma_local_datasource.dart';
import 'package:skala/data/firma/datasources/firma_remote_datasource.dart';
import 'package:skala/data/firma/repositories/firma_repository_impl.dart';
import 'package:skala/data/instalacion/datasources/instalacion_local_datasource.dart';
import 'package:skala/data/instalacion/datasources/instalacion_pieza_remote_datasource.dart';
import 'package:skala/data/instalacion/repositories/instalacion_pieza_repository_impl.dart';
import 'package:skala/data/instalacion/repositories/instalacion_repository_impl.dart';
import 'package:skala/data/instalacion_referencia/datasources/instalacion_referencia_local_datasource.dart';
import 'package:skala/data/instalacion_referencia/datasources/instalacion_referencia_remote_datasource.dart';
import 'package:skala/data/instalacion_referencia/repositories/instalacion_referencia_repository_impl.dart';
import 'package:skala/data/noconformidades/datasources/noconformidad_local_datasource.dart';
import 'package:skala/data/noconformidades/datasources/noconformidad_remote_datasource.dart';
import 'package:skala/data/noconformidades/repositories/noconformidad_repository_impl.dart';
import 'package:skala/data/obras/datasources/recepcion_local_datasource.dart';
import 'package:skala/data/obras/datasources/recepcion_remote_datasource.dart';
import 'package:skala/data/obras/repositories/recepcion_remision_repository_impl.dart';
import 'package:skala/data/piezas/datasources/recibe_obra_remote_datasource.dart';
import 'package:skala/data/piezas/repositories/recibe_obra_repository_impl.dart';
import 'package:skala/data/seguimiento/datasources/seguimiento_local_datasource.dart';
import 'package:skala/data/seguimiento/datasources/seguimiento_remote_datasource.dart';
import 'package:skala/data/seguimiento/repositories/seguimiento_repository_impl.dart';
import 'package:skala/data/sync/pending_attachment_repository_impl.dart';
import 'package:skala/data/sync/pending_sync_local_datasource.dart';
import 'package:skala/data/sync/pending_sync_repository_impl.dart';
import 'package:skala/domain/repositories/pending_sync_repository.dart';

final offlineModeStore = OfflineModeStore();
final networkStatus = NetworkStatus();

final recepcionLocalDatasource = RecepcionLocalDatasource(appDatabase);
final seguimientoLocalDatasource = SeguimientoLocalDatasource(appDatabase);

final _pendingSyncLocal = PendingSyncLocalDatasource(appDatabase);
final PendingSyncRepository pendingSyncRepository = PendingSyncRepositoryImpl(
  _pendingSyncLocal,
  offlineModeStore,
);

// Fix: fotos de la cola en archivo (error 3); compartido por envío y flush.
final pendingAttachmentFiles = PendingAttachmentFiles(
  PendingAttachmentRepositoryImpl(),
);

FlushPendingSync createFlushPendingSync({
  required AuthSessionStore sessionStore,
  required EnsureRemoteSession ensureSession,
}) {
  // Fix: todas las peticiones del flush renuevan el token y reintentan
  // una vez ante 401 (antes seguimiento y NC iban sin renovar).
  final authorized = AuthorizedRequest(sessionStore, ensureSession);
  final recepcionRemote = RecepcionRemoteDatasource(authorized: authorized);
  final recepcion = RecepcionRemisionRepositoryImpl(
    recepcionRemote,
    local: recepcionLocalDatasource,
  );
  // Fix: flush de recibe-obra sin network/pending (no reencolar en el flush).
  final recibeObra = RecibeObraRepositoryImpl(
    RecibeObraRemoteDatasource(authorized: authorized),
    local: recepcionLocalDatasource,
  );
  final etiquetaRemote = EtiquetaRemoteDatasource(authorized: authorized);
  final etiqueta = EtiquetaRepositoryImpl(etiquetaRemote, ensureSession);
  final firmaRemote = FirmaRemoteDatasource(authorized: authorized);
  final firma = FirmaRepositoryImpl(FirmaLocalDatasource(), firmaRemote);
  final instalacion = InstalacionRepositoryImpl(
    InstalacionLocalDatasource(appDatabase),
  );
  final seguimientoRemote = SeguimientoRemoteDatasource(authorized: authorized);
  final seguimiento = SeguimientoRepositoryImpl(
    seguimientoLocalDatasource,
    seguimientoRemote,
  );
  final noconformidadEtiquetaRemote = EtiquetaRemoteDatasource(
    authorized: authorized,
  );
  final noconformidadEtiquetaRepository = EtiquetaRepositoryImpl(
    noconformidadEtiquetaRemote,
    ensureSession,
  );
  final noconformidad = NoconformidadRepositoryImpl(
    noconformidadEtiquetaRepository,
    NoconformidadLocalDatasource(appDatabase),
    NoconformidadRemoteDatasource(authorized: authorized),
  );
  return FlushPendingSync(
    pending: pendingSyncRepository,
    recepcion: recepcion,
    recibeObra: recibeObra,
    etiqueta: etiqueta,
    firma: firma,
    instalacion: instalacion,
    // Fix: % por pieza encolado → endpoint /orden-produccion/{op}/pieza/{n}.
    instalacionPieza: InstalacionPiezaRepositoryImpl(
      InstalacionPiezaRemoteDatasource(authorized: authorized),
      ensureSession,
    ),
    seguimiento: seguimiento,
    noconformidad: noconformidad,
    // Instalación masiva encolada; sin network/pending para no reencolar.
    instalacionReferencia: InstalacionReferenciaRepositoryImpl(
      InstalacionReferenciaRemoteDatasource(authorized: authorized),
      InstalacionReferenciaLocalDatasource(appDatabase),
    ),
    attachmentFiles: pendingAttachmentFiles,
    notifyDriverSigned: createNotifyDriverSignedUseCase(),
    noconformidadChanges: noconformidadesChangeSignal,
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
