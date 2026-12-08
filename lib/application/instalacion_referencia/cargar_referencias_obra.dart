import 'package:skala/core/error/app_exception.dart';
import 'package:skala/domain/entities/architectural_reference.dart';
import 'package:skala/domain/repositories/instalacion_referencia_repository.dart';

/// Filtros rápidos de la lista de referencias.
enum FiltroReferencias { todas, porInstalar, enProceso, completas }

/// Referencias de la obra (con caché offline) y su filtro rápido por estado.
class CargarReferenciasObraUseCase {
  CargarReferenciasObraUseCase(this._repository);

  final InstalacionReferenciaRepository _repository;

  Future<List<ArchitecturalReference>> call(String obraCode) {
    final code = obraCode.trim();
    if (code.isEmpty) {
      throw const ValidationException('Código de obra obligatorio');
    }
    return _repository.fetchReferences(code);
  }

  /// Aplica el filtro sin volver a pedir datos. «Sin referencia» queda al
  /// final, como la entrega el API.
  static List<ArchitecturalReference> filtrar(
    List<ArchitecturalReference> referencias,
    FiltroReferencias filtro,
  ) {
    bool cumple(ArchitecturalReference r) => switch (filtro) {
      FiltroReferencias.todas => true,
      FiltroReferencias.porInstalar => r.toInstall > 0,
      FiltroReferencias.enProceso => r.inProgress > 0,
      FiltroReferencias.completas => r.isComplete,
    };
    return referencias.where(cumple).toList(growable: false);
  }

  /// Cuántas referencias hay en cada filtro (para los chips).
  static Map<FiltroReferencias, int> conteos(
    List<ArchitecturalReference> referencias,
  ) => {
    for (final filtro in FiltroReferencias.values)
      filtro: filtrar(referencias, filtro).length,
  };
}
