import 'package:skala/application/detalle_remision/purgar_recepciones_completadas.dart';
import 'package:skala/application/firma/purgar_firmas_completadas.dart';
import 'package:skala/application/seguimiento/purgar_publicaciones_completadas.dart';
import 'package:skala/core/auth/auth_session_store.dart';
import 'package:skala/core/auth/ensure_remote_session.dart';
import 'package:skala/core/di/core_singletons_composition.dart';
import 'package:skala/core/di/network_composition.dart';
import 'package:skala/core/network/authorized_request.dart';
import 'package:skala/data/firma/datasources/firma_local_datasource.dart';
import 'package:skala/data/firma/datasources/firma_remote_datasource.dart';
import 'package:skala/data/firma/datasources/firma_sync_local_datasource.dart';
import 'package:skala/data/firma/repositories/firma_repository_impl.dart';
import 'package:skala/data/obras/datasources/recepcion_remote_datasource.dart';
import 'package:skala/data/obras/repositories/recepcion_remision_repository_impl.dart';
import 'package:skala/data/seguimiento/datasources/seguimiento_remote_datasource.dart';
import 'package:skala/data/seguimiento/repositories/seguimiento_repository_impl.dart';

PurgarFirmasCompletadasUseCase createPurgarFirmasCompletadasWired({
  required AuthSessionStore sessionStore,
  required EnsureRemoteSession ensureSession,
}) {
  final repository = FirmaRepositoryImpl(
    FirmaLocalDatasource(),
    FirmaRemoteDatasource(
      authorized: AuthorizedRequest(sessionStore, ensureSession),
    ),
    syncLocal: FirmaSyncLocalDatasource(appDatabase),
  );
  return PurgarFirmasCompletadasUseCase(repository, pendingSyncRepository);
}

PurgarRecepcionesCompletadasUseCase createPurgarRecepcionesCompletadasWired({
  required AuthSessionStore sessionStore,
  required EnsureRemoteSession ensureSession,
}) {
  final repository = RecepcionRemisionRepositoryImpl(
    RecepcionRemoteDatasource(
      authorized: AuthorizedRequest(sessionStore, ensureSession),
    ),
    local: recepcionLocalDatasource,
    network: networkStatus,
    pending: pendingSyncRepository,
  );
  return PurgarRecepcionesCompletadasUseCase(repository, pendingSyncRepository);
}

PurgarPublicacionesCompletadasUseCase
createPurgarPublicacionesSeguimientoWired({
  required AuthSessionStore sessionStore,
  required EnsureRemoteSession ensureSession,
}) {
  // Fix: el envío de seguimientos también renueva el token (AuthorizedRequest).
  final repository = SeguimientoRepositoryImpl(
    seguimientoLocalDatasource,
    SeguimientoRemoteDatasource(
      authorized: AuthorizedRequest(sessionStore, ensureSession),
    ),
  );
  return PurgarPublicacionesCompletadasUseCase(
    repository,
    pendingSyncRepository,
  );
}
