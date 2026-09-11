import 'package:skala/domian/entities/noconformidad/noconformidad.dart';
import 'package:skala/domian/repositories/noconformidad_repository.dart';

// Fix: nombre alineado al controller (GuardarNoconformidadUseCase).
class GuardarNoconformidadUseCase {
  GuardarNoconformidadUseCase(this._repository);

  final NoconformidadRepository _repository;

  Future<void> call(Noconformidad item) => _repository.guardar(item);
}
