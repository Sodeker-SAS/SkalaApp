import 'package:skala/core/auth/auth_session_store.dart';
import 'package:skala/core/auth/ensure_remote_session.dart';
import 'package:skala/core/di/network_composition.dart';
import 'package:skala/core/network/authorized_request.dart';
import 'package:skala/data/auth/datasources/auth_remote_datasource.dart';
import 'package:skala/data/auth/datasources/sesion_local_datasource.dart';
import 'package:skala/data/auth/repositories/auth_repository_impl.dart';
import 'package:skala/data/auth/repositories/sesion_local_repository_impl.dart';
import 'package:skala/data/firma/datasources/firma_local_datasource.dart';
import 'package:skala/data/firma/datasources/firma_remote_datasource.dart';
import 'package:skala/data/firma/datasources/firma_sync_local_datasource.dart';
import 'package:skala/data/firma/repositories/firma_repository_impl.dart';
import 'package:skala/data/instalacion/datasources/instalacion_local_datasource.dart';
import 'package:skala/data/instalacion/repositories/instalacion_repository_impl.dart';
import 'package:skala/data/local/app_database.dart';
import 'package:skala/data/obras/datasources/recepcion_remote_datasource.dart';
import 'package:skala/data/obras/datasources/remision_detalle_local_datasource.dart';
import 'package:skala/data/obras/datasources/remision_detalle_remote_datasource.dart';
import 'package:skala/data/obras/datasources/remisiones_local_datasource.dart';
import 'package:skala/data/obras/datasources/remisiones_remote_datasource.dart';
import 'package:skala/data/obras/detalles_remision/remision_detalle_fetch_cache.dart';
import 'package:skala/data/obras/repositories/recepcion_remision_repository_impl.dart';
import 'package:skala/data/obras/repositories/remision_repository_impl.dart';
import 'package:skala/data/piezas/datasources/recibe_obra_remote_datasource.dart';
import 'package:skala/data/piezas/repositories/recibe_obra_repository_impl.dart';
import 'package:skala/data/seguimiento/datasources/seguimiento_remote_datasource.dart';
import 'package:skala/data/seguimiento/repositories/seguimiento_repository_impl.dart';

final appDatabase = AppDatabase();

final authSessionStore = AuthSessionStore();
final _authRemoteDatasource = AuthRemoteDatasource();
final _sesionLocalDatasource = SesionLocalDatasource();
final sesionLocalRepository = SesionLocalRepositoryImpl(_sesionLocalDatasource);
final authRepository = AuthRepositoryImpl(
  _authRemoteDatasource,
  sesionLocalRepository,
  authSessionStore,
);

// Fix: renovar token vencido con red antes de GET (no tratar sesión como offline).
final ensureRemoteSession = EnsureRemoteSession(
  authRepository,
  authSessionStore,
);

// Fix: punto único para peticiones con token (renueva + reintenta ante 401).
final authorizedRequest = AuthorizedRequest(
  authSessionStore,
  ensureRemoteSession,
);

final instalacionRepository = InstalacionRepositoryImpl(
  InstalacionLocalDatasource(appDatabase),
);

final firmaRepository = FirmaRepositoryImpl(
  FirmaLocalDatasource(),
  FirmaRemoteDatasource(authorized: authorizedRequest),
  syncLocal: FirmaSyncLocalDatasource(appDatabase),
);

final _remisionesLocalDatasource = RemisionesLocalDatasource(appDatabase);
final _remisionesRemoteDatasource = RemisionesRemoteDatasource(
  authorized: authorizedRequest,
);

RemisionRepositoryImpl createRemisionRepository() => RemisionRepositoryImpl(
  _remisionesRemoteDatasource,
  _remisionesLocalDatasource,
  offlineModeStore,
  networkStatus,
  ensureRemoteSession,
);

// Fix: local durable para recepción offline (antes el repo no tenía datasource).
final recepcionRemisionRepository = RecepcionRemisionRepositoryImpl(
  RecepcionRemoteDatasource(authorized: authorizedRequest),
  local: recepcionLocalDatasource,
  network: networkStatus,
  pending: pendingSyncRepository,
);

// Fix: recepción por OP del tab Detalles (POST /api/v1/piezas/recibe-obra).
final recibeObraRepository = RecibeObraRepositoryImpl(
  RecibeObraRemoteDatasource(authorized: authorizedRequest),
  local: recepcionLocalDatasource,
  network: networkStatus,
  pending: pendingSyncRepository,
);

final _remisionDetalleRemoteDatasource = RemisionDetalleRemoteDatasource(
  authorized: authorizedRequest,
);
final _remisionDetalleLocalDatasource = RemisionDetalleLocalDatasource(
  appDatabase,
);

final remisionDetalleFetchCache = RemisionDetalleFetchCache(
  _remisionDetalleRemoteDatasource,
  _remisionDetalleLocalDatasource,
  offlineModeStore,
  networkStatus,
  ensureRemoteSession,
);

final _seguimientoRemoteDatasource = SeguimientoRemoteDatasource(
  authorized: authorizedRequest,
);
final seguimientoRepository = SeguimientoRepositoryImpl(
  seguimientoLocalDatasource,
  _seguimientoRemoteDatasource,
);
