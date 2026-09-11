import 'package:skala/application/detalle_remision/purgar_recepciones_completadas.dart';
import 'package:skala/application/firma/purgar_firmas_completadas.dart';
import 'package:skala/core/auth/auth_session_store.dart';
import 'package:skala/core/di/network_composition.dart';
import 'package:skala/data/firma/datasources/firma_local_datasource.dart';
import 'package:skala/data/firma/datasources/firma_remote_datasource.dart';
import 'package:skala/data/firma/datasources/firma_sync_local_datasource.dart';
import 'package:skala/data/firma/repositories/firma_repository_impl.dart';
import 'package:skala/data/obras/datasources/recepcion_remote_datasource.dart';
import 'package:skala/data/obras/repositories/recepcion_remision_repository_impl.dart';

// Fix: auditoría 2026-09-11 (P1) — PurgarFirmasCompletadasUseCase y
// PurgarRecepcionesCompletadasUseCase existían (application/) pero nadie los
// instanciaba ni los llamaba; solo la purga de instalación estaba cableada.
// Mismo patrón "Wired" que createPurgarInstalacionesCompletadasWired en
// instalar_composition.dart: archivo aparte para no seguir creciendo
// app_composition.dart (ya por encima del límite de 300 líneas).
PurgarFirmasCompletadasUseCase createPurgarFirmasCompletadasWired({
  required AuthSessionStore sessionStore,
}) {
  final repository = FirmaRepositoryImpl(
    FirmaLocalDatasource(),
    FirmaRemoteDatasource(sessionStore: sessionStore),
    // Fix: sin syncLocal, enviarFirmaRemision nunca registraba "firma
    // enviada" (mismo hueco que tenía _firmaRepository en
    // app_composition.dart); sin ese registro la purga no tenía qué borrar.
    syncLocal: FirmaSyncLocalDatasource(),
  );
  return PurgarFirmasCompletadasUseCase(repository, pendingSyncRepository);
}

PurgarRecepcionesCompletadasUseCase createPurgarRecepcionesCompletadasWired({
  required AuthSessionStore sessionStore,
}) {
  // Fix: reutiliza el mismo local datasource que el repo real de la app
  // (recepcionLocalDatasource, singleton en network_composition.dart) para
  // ver y purgar exactamente lo que la app fue guardando.
  final repository = RecepcionRemisionRepositoryImpl(
    RecepcionRemoteDatasource(sessionStore: sessionStore),
    local: recepcionLocalDatasource,
    network: networkStatus,
    pending: pendingSyncRepository,
  );
  return PurgarRecepcionesCompletadasUseCase(
    repository,
    pendingSyncRepository,
  );
}
