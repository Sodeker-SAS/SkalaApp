import 'package:skala/domain/entities/seguimiento/seguimiento_adjunto.dart';
import 'package:skala/domain/repositories/seguimiento_obra_repository.dart';

class CargarAdjuntosSeguimientoUseCase {
  CargarAdjuntosSeguimientoUseCase(this._repository);

  final SeguimientoObraRepository _repository;

  Future<List<SeguimientoAdjunto>> call(int trackingCode) {
    return _repository.fetchAttachments(trackingCode);
  }
}
