import 'package:skala/domain/entities/noconformidad/noconformidad.dart';
import 'package:skala/domain/repositories/noconformidad_repository.dart';

// Fix: orquesta la carga; datos salen de detalles remisión (vía NoconformidadRepository).
class CargarNoconformidadesUseCase {
  CargarNoconformidadesUseCase(this._repository);

  final NoconformidadRepository _repository;

  // Fix: por remisión o por obra (como seguimientos); antes devolvía todas.
  Future<List<Noconformidad>> call({
    String? codigoRemision,
    String? consecutivoObra,
  }) async {
    final all = await _repository.fetchAll();
    return all
        .where(
          (n) => n.perteneceA(
            codigoRemision: codigoRemision,
            consecutivoObra: consecutivoObra,
          ),
        )
        .toList();
  }
}
