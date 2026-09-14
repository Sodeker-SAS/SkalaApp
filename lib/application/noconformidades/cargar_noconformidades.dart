import 'package:skala/domain/entities/noconformidad/noconformidad.dart';
import 'package:skala/domain/repositories/noconformidad_repository.dart';

// Fix: orquesta la carga; datos salen de detalles remisión (vía NoconformidadRepository).
class CargarNoconformidadesUseCase {
  CargarNoconformidadesUseCase(this._repository);

  final NoconformidadRepository _repository;

  Future<List<Noconformidad>> call() => _repository.fetchAll();
}
