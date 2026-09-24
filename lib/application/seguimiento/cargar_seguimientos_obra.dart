import 'package:skala/domain/entities/seguimiento/seguimiento_obra.dart';
import 'package:skala/domain/repositories/seguimiento_obra_repository.dart';

class CargarSeguimientosObraUseCase {
  CargarSeguimientosObraUseCase(this._repository);

  final SeguimientoObraRepository _repository;

  Future<List<SeguimientoObra>> call(String projectCode) async {
    final items = await _repository.fetchByProject(projectCode);
    // Fix: más recientes primero; fecha_crea no trae hora → desempate por código.
    return [...items]..sort((a, b) {
      final byDate = (b.createdAt ?? DateTime(0)).compareTo(
        a.createdAt ?? DateTime(0),
      );
      return byDate != 0 ? byDate : b.code.compareTo(a.code);
    });
  }
}
