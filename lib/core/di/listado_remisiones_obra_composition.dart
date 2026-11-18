import 'package:skala/application/detalle_remision/cargar_detalles_remision_detalles.dart';
import 'package:skala/application/remisiones/cargar_remisiones.dart';
import 'package:skala/data/obras/detalles_remision/remision_detalle_fetch_cache.dart';
import 'package:skala/data/obras/repositories/detalles_remision_detalles_repository_impl.dart';
import 'package:skala/domain/repositories/remision_repository.dart';
import 'package:skala/presentation/controller/listado_remisiones_obra_controller.dart';

// Fix: satélite de composición (mismo patrón que scaner_composition.dart) para no
// seguir haciendo crecer app_composition.dart, que ya supera las 300 líneas.
ListadoRemisionesObraController createListadoRemisionesObraControllerWired({
  required RemisionRepository repository,
  required RemisionDetalleFetchCache detalleFetchCache,
}) {
  final cargarRemisiones = CargarRemisionesUseCase(repository);
  final detallesRepository = DetallesRemisionDetallesRepositoryImpl(
    detalleFetchCache,
  );
  final cargarDetalles = CargarDetallesRemisionDetalles(detallesRepository);
  return ListadoRemisionesObraController(
    cargarRemisiones,
    cargarDetalles,
    invalidateDetalleFetchCache: detalleFetchCache.invalidate,
  );
}
