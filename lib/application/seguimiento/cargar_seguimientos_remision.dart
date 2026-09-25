import 'package:skala/application/seguimiento/ordenar_seguimientos.dart';
import 'package:skala/domain/entities/seguimiento/seguimiento_obra.dart';
import 'package:skala/domain/repositories/seguimiento_obra_repository.dart';

class CargarSeguimientosRemisionUseCase {
  CargarSeguimientosRemisionUseCase(this._repository);

  final SeguimientoObraRepository _repository;

  Future<List<SeguimientoObra>> call(String remisionCode) async {
    final items = await _repository.fetchByRemision(remisionCode);
    return sortSeguimientosNewestFirst(items);
  }
}
