import 'package:skala/application/instalacion_referencia/cargar_referencias_obra.dart';
import 'package:skala/application/instalacion_referencia/cargar_unidades_referencia.dart';
import 'package:skala/application/instalacion_referencia/instalar_unidades_lote.dart';
import 'package:skala/core/di/core_singletons_composition.dart';
import 'package:skala/core/di/network_composition.dart';
import 'package:skala/data/instalacion_referencia/datasources/instalacion_referencia_local_datasource.dart';
import 'package:skala/data/instalacion_referencia/datasources/instalacion_referencia_remote_datasource.dart';
import 'package:skala/data/instalacion_referencia/repositories/instalacion_referencia_repository_impl.dart';
import 'package:skala/domain/repositories/instalacion_referencia_repository.dart';
import 'package:skala/presentation/controller/referencias_obra_controller.dart';

// DI de instalación por referencia (referencias → unidades → lote).
final InstalacionReferenciaRepository instalacionReferenciaRepository =
    InstalacionReferenciaRepositoryImpl(
      InstalacionReferenciaRemoteDatasource(authorized: authorizedRequest),
      InstalacionReferenciaLocalDatasource(appDatabase),
      network: networkStatus,
      ensureSession: ensureRemoteSession,
      offline: offlineModeStore,
      pending: pendingSyncRepository,
    );

CargarReferenciasObraUseCase createCargarReferenciasObra() =>
    CargarReferenciasObraUseCase(instalacionReferenciaRepository);

CargarUnidadesReferenciaUseCase createCargarUnidadesReferencia() =>
    CargarUnidadesReferenciaUseCase(instalacionReferenciaRepository);

InstalarUnidadesLoteUseCase createInstalarUnidadesLote() =>
    InstalarUnidadesLoteUseCase(instalacionReferenciaRepository);

ReferenciasObraController createReferenciasObraController() =>
    ReferenciasObraController(createCargarReferenciasObra());
