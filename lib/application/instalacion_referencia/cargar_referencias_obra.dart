import 'package:skala/core/error/app_exception.dart';
import 'package:skala/domain/entities/architectural_reference.dart';
import 'package:skala/domain/repositories/instalacion_referencia_repository.dart';

/// Filtros rápidos de la lista de referencias: las que tienen al menos una
/// unidad en ese estado (como en el mockup).
enum FiltroReferencias { todas, porInstalar, enProceso, instaladas }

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
      FiltroReferencias.porInstalar => r.pendingInstall > 0,
      FiltroReferencias.enProceso => r.inProgress > 0,
      FiltroReferencias.instaladas => r.installed > 0,
    };
    return referencias.where(cumple).toList(growable: false);
  }

  /// Unidades de la obra en cada estado (los números de los chips).
  static Map<FiltroReferencias, int> conteos(
    List<ArchitecturalReference> referencias,
  ) {
    int sum(int Function(ArchitecturalReference r) f) =>
        referencias.fold(0, (total, r) => total + f(r));
    return {
      FiltroReferencias.todas: referencias.length,
      FiltroReferencias.porInstalar: sum((r) => r.pendingInstall),
      FiltroReferencias.enProceso: sum((r) => r.inProgress),
      FiltroReferencias.instaladas: sum((r) => r.installed),
    };
  }

  /// Búsqueda local por referencia, serie o ubicación.
  static List<ArchitecturalReference> buscar(
    List<ArchitecturalReference> referencias,
    String texto,
  ) {
    final q = texto.trim().toLowerCase();
    if (q.isEmpty) return referencias;
    return referencias
        .where(
          (r) => [
            r.displayName,
            r.series ?? '',
            r.location ?? '',
          ].any((v) => v.toLowerCase().contains(q)),
        )
        .toList(growable: false);
  }
}
