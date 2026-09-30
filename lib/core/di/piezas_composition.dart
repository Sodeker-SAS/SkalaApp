import 'package:skala/application/piezas/buscar_pieza_escaneada.dart';
import 'package:skala/application/piezas/cargar_piezas_obra.dart';
import 'package:skala/application/piezas/cargar_piezas_remision.dart';
import 'package:skala/application/piezas/enviar_recepcion_pieza_escaneada.dart';
import 'package:skala/core/di/core_singletons_composition.dart';
import 'package:skala/data/piezas/datasources/piezas_remote_datasource.dart';
import 'package:skala/data/piezas/repositories/pieza_obra_repository_impl.dart';
import 'package:skala/presentation/controller/piezas_obra_controller.dart';
import 'package:skala/presentation/controller/piezas_remision_controller.dart';

// Fix: DI de GET /api/v1/piezas (tab Instalar de la obra + tab Detalles de la remisión).
PiezaObraRepositoryImpl _createPiezaObraRepository() => PiezaObraRepositoryImpl(
  PiezasRemoteDatasource(sessionStore: authSessionStore),
  ensureRemoteSession,
);

PiezasObraController createPiezasObraController() =>
    PiezasObraController(CargarPiezasObraUseCase(_createPiezaObraRepository()));

// Fix: escáner consulta la pieza de la etiqueta en /api/v1/piezas.
BuscarPiezaEscaneadaUseCase createBuscarPiezaEscaneadaUseCase() =>
    BuscarPiezaEscaneadaUseCase(_createPiezaObraRepository());

// Fix: recibir desde el escáner envía POST /api/v1/piezas/recibe-obra.
EnviarRecepcionPiezaEscaneadaUseCase createEnviarRecepcionPiezaEscaneada() =>
    EnviarRecepcionPiezaEscaneadaUseCase(recibeObraRepository);

PiezasRemisionController createPiezasRemisionController() =>
    PiezasRemisionController(
      CargarPiezasRemisionUseCase(_createPiezaObraRepository()),
    );
