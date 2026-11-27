import 'package:skala/application/especificaciones/cargar_especificacion_remision.dart';
import 'package:skala/core/di/core_singletons_composition.dart';
import 'package:skala/data/especificaciones/datasources/especificacion_remision_datasource.dart';
import 'package:skala/data/especificaciones/datasources/especificacion_remision_fake_datasource.dart';
import 'package:skala/data/especificaciones/datasources/especificacion_remision_remote_datasource.dart';
import 'package:skala/data/especificaciones/repositories/especificacion_remision_repository_impl.dart';
import 'package:skala/presentation/controller/especificacion_remision_controller.dart';

const bool _useFakeSpecifications = true;

EspecificacionRemisionDatasource _createSpecificationDatasource() =>
    _useFakeSpecifications
    ? const EspecificacionRemisionFakeDatasource()
    : EspecificacionRemisionRemoteDatasource(authorized: authorizedRequest);
EspecificacionRemisionRepositoryImpl _createSpecificationRepository() =>
    EspecificacionRemisionRepositoryImpl(
      _createSpecificationDatasource(),
      ensureRemoteSession,
    );

EspecificacionRemisionController createEspecificacionRemisionController() =>
    EspecificacionRemisionController(
      CargarEspecificacionRemisionUseCase(_createSpecificationRepository()),
    );
