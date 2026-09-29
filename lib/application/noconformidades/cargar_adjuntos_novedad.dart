import 'package:skala/domain/entities/seguimiento/seguimiento_adjunto.dart';
import 'package:skala/domain/repositories/novedad_instalacion_repository.dart';

// Fix: fotos de una NC del backend (GET /novedades/instalacion/adjuntos).
class CargarAdjuntosNovedadUseCase {
  CargarAdjuntosNovedadUseCase(this._repository);

  final NovedadInstalacionRepository _repository;

  Future<List<SeguimientoAdjunto>> call(int novedadCode) =>
      _repository.fetchAttachments(novedadCode);
}
