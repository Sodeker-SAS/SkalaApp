import 'package:skala/application/detalle_remision/cargar_detalles_remision_detalles.dart';
import 'package:skala/application/noconformidades/buscar_noconformidad_por_codigo.dart';
import 'package:skala/application/noconformidades/cargar_noconformidades.dart';
import 'package:skala/application/noconformidades/guardar_noconformidad.dart';
import 'package:skala/application/remisiones/cargar_remisiones.dart';
import 'package:skala/core/di/core_singletons_composition.dart';
import 'package:skala/core/di/network_composition.dart';
import 'package:skala/data/auth/etiqueta/datasources/etiqueta_local_datasource.dart';
import 'package:skala/data/auth/etiqueta/datasources/etiqueta_remote_datasource.dart';
import 'package:skala/data/auth/etiqueta/repositories/etiqueta_repository_impl.dart';
import 'package:skala/data/noconformidades/datasources/noconformidad_local_datasource.dart';
import 'package:skala/data/noconformidades/datasources/noconformidad_remote_datasource.dart';
import 'package:skala/data/noconformidades/repositories/noconformidad_repository_impl.dart';
import 'package:skala/data/obras/repositories/detalles_remision_detalles_repository_impl.dart';
import 'package:skala/presentation/controller/noconformidades_controller.dart';

NoconformidadesController createNoconformidadesController({
  String? codigoRemision,
  String? consecutivoObra,
}) {
  final detallesRepository = DetallesRemisionDetallesRepositoryImpl(
    remisionDetalleFetchCache,
  );
  final etiquetaRemote = EtiquetaRemoteDatasource(
    sessionStore: authSessionStore,
  );
  // Fix: NC reutiliza el mismo cache SQLite de etiqueta que el escáner.
  final etiquetaRepository = EtiquetaRepositoryImpl(
    etiquetaRemote,
    ensureRemoteSession,
    local: EtiquetaLocalDatasource(appDatabase),
    offline: offlineModeStore,
    network: networkStatus,
  );
  final ncLocal = NoconformidadLocalDatasource();
  final ncRemote = NoconformidadRemoteDatasource(sessionStore: authSessionStore);
  final ncRepository = NoconformidadRepositoryImpl(
    etiquetaRepository,
    ncLocal,
    ncRemote,
  );
  final cargar = CargarNoconformidadesUseCase(ncRepository);
  final buscar = BuscarNoconformidadPorCodigoUseCase(ncRepository);
  final cargarDetalles = CargarDetallesRemisionDetalles(detallesRepository);
  final cargarRemisiones = CargarRemisionesUseCase(createRemisionRepository());
  final guardar = GuardarNoconformidadUseCase(ncRepository);

  return NoconformidadesController(
    cargar,
    buscar,
    cargarDetalles,
    cargarRemisiones,
    guardar,
    codigoRemision: codigoRemision,
    consecutivoObra: consecutivoObra,
  );
}
