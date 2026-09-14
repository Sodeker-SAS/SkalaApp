import 'package:skala/application/remisiones/cargar_remisiones.dart';
import 'package:skala/application/seguimiento/cargar_publicaciones_seguimiento.dart';
import 'package:skala/application/seguimiento/guardar_publicacion_seguimiento.dart';
import 'package:skala/application/seguimiento/purgar_publicaciones_completadas.dart';
import 'package:skala/core/di/core_singletons_composition.dart';
import 'package:skala/core/di/sync_purge_composition.dart';
import 'package:skala/presentation/controller/seguimiento_controller.dart';

SeguimientoController createSeguimientoController({
  String? codigoRemisionContexto,
  String? consecutivoObra,
}) {
  final remisionRepository = createRemisionRepository();
  final cargarRemisiones = CargarRemisionesUseCase(remisionRepository);
  final cargarPublicaciones = CargarPublicacionesSeguimientoUseCase(
    seguimientoRepository,
  );
  final guardarPublicacion = GuardarPublicacionSeguimientoUseCase(
    seguimientoRepository,
  );
  return SeguimientoController(
    cargarRemisiones: cargarRemisiones,
    cargarPublicaciones: cargarPublicaciones,
    guardarPublicacion: guardarPublicacion,
    codigoRemisionContexto: codigoRemisionContexto,
    consecutivoObra: consecutivoObra,
  );
}

// Fix: seguimiento — mismo wrapper que firma/recepción para menu_scope.dart.
PurgarPublicacionesCompletadasUseCase
createPurgarPublicacionesSeguimientoCompletadas() =>
    createPurgarPublicacionesSeguimientoWired(sessionStore: authSessionStore);
