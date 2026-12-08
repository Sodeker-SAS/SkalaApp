import 'package:skala/core/error/app_exception.dart';
import 'package:skala/domain/entities/installable_unit.dart';
import 'package:skala/domain/repositories/instalacion_referencia_repository.dart';

/// Filtros rápidos de unidades. porInstalar = recibidas pendientes o en
/// proceso (la lista principal); instaladas va en su propia pestaña.
enum FiltroUnidades {
  porInstalar,
  pendientes,
  enProceso,
  instaladas,
  noRecibidas,
}

/// Unidades de una referencia (con caché offline), ordenadas por ubicación
/// en obra y luego OP y pieza.
class CargarUnidadesReferenciaUseCase {
  CargarUnidadesReferenciaUseCase(this._repository);

  final InstalacionReferenciaRepository _repository;

  /// [contractItemId] null = «Sin referencia».
  Future<List<InstallableUnit>> call({
    required String obraCode,
    required int? contractItemId,
  }) async {
    final code = obraCode.trim();
    if (code.isEmpty) {
      throw const ValidationException('Código de obra obligatorio');
    }
    final unidades = await _repository.fetchUnits(
      obraCode: code,
      contractItemId: contractItemId,
    );
    return ordenar(unidades);
  }

  static List<InstallableUnit> ordenar(List<InstallableUnit> unidades) {
    final copia = [...unidades];
    copia.sort((a, b) {
      final porUbicacion = _natural(
        a.siteLocation ?? '￿',
        b.siteLocation ?? '￿',
      );
      if (porUbicacion != 0) return porUbicacion;
      final porOp = _natural(a.productionOrder, b.productionOrder);
      return porOp != 0 ? porOp : a.piece.compareTo(b.piece);
    });
    return copia;
  }

  static List<InstallableUnit> filtrar(
    List<InstallableUnit> unidades,
    FiltroUnidades filtro,
  ) {
    bool cumple(InstallableUnit u) => switch (filtro) {
      FiltroUnidades.porInstalar => u.canInstall,
      FiltroUnidades.pendientes => u.isReceivedAtSite && u.isPending,
      FiltroUnidades.enProceso => u.isReceivedAtSite && u.isInProgress,
      FiltroUnidades.instaladas => u.isInstalled,
      FiltroUnidades.noRecibidas => !u.isReceivedAtSite && !u.isInstalled,
    };
    return unidades.where(cumple).toList(growable: false);
  }

  static Map<FiltroUnidades, int> conteos(List<InstallableUnit> unidades) => {
    for (final filtro in FiltroUnidades.values)
      filtro: filtrar(unidades, filtro).length,
  };

  /// Orden natural sin mayúsculas: "APTO 2" antes que "APTO 10".
  static int _natural(String a, String b) {
    final pattern = RegExp(r'(\d+)|(\D+)');
    final pa = pattern.allMatches(a.toLowerCase()).map((m) => m[0]!).toList();
    final pb = pattern.allMatches(b.toLowerCase()).map((m) => m[0]!).toList();
    for (var i = 0; i < pa.length && i < pb.length; i++) {
      final na = int.tryParse(pa[i]);
      final nb = int.tryParse(pb[i]);
      final cmp = (na != null && nb != null)
          ? na.compareTo(nb)
          : pa[i].compareTo(pb[i]);
      if (cmp != 0) return cmp;
    }
    return pa.length.compareTo(pb.length);
  }
}
