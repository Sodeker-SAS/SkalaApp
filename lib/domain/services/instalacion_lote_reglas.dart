import 'package:skala/domain/entities/installable_unit.dart';
import 'package:skala/domain/services/pasos_instalacion_reglas.dart';

/// Reglas de la instalación masiva, iguales a las de Skala
/// (InstalacionPiezaService::registrarInstalacionLote): los pasos se suman,
/// nunca se quitan; el % sale de los pasos (20 % c/u) y no baja; el estado
/// sale del %.
abstract final class InstalacionLoteReglas {
  static List<String> get pasosCompletos =>
      List.unmodifiable(PasosInstalacionReglas.codigosPasos);

  /// Pasos válidos, sin repetir y en el orden de los pasos.
  static List<String> normalizarPasos(Iterable<String> pasos) {
    final pedidos = pasos.map((p) => p.trim().toLowerCase()).toSet();
    return [
      for (final codigo in PasosInstalacionReglas.codigosPasos)
        if (pedidos.contains(codigo)) codigo,
    ];
  }

  static bool sonPasosValidos(Iterable<String> pasos) => pasos.every(
    (p) => PasosInstalacionReglas.codigosPasos.contains(p.trim().toLowerCase()),
  );

  /// Pasos de [pasos] que la unidad ya tenía (para avisar antes de confirmar).
  static List<String> pasosYaRegistrados(
    InstallableUnit unidad,
    List<String> pasos,
  ) {
    final tiene = unidad.installationSteps.map((p) => p.toLowerCase()).toSet();
    return [
      for (final p in normalizarPasos(pasos))
        if (tiene.contains(p)) p,
    ];
  }

  /// La unidad como quedará después de sumarle [pasos].
  static InstallableUnit aplicar(InstallableUnit unidad, List<String> pasos) {
    final todos = <String>{...unidad.installationSteps, ...pasos};
    final conocidos = normalizarPasos(todos);
    final otros = todos.where(
      (p) => !PasosInstalacionReglas.codigosPasos.contains(p),
    );
    final porPasos =
        (conocidos.length * PasosInstalacionReglas.incrementoEntero)
            .clamp(0, 100)
            .toDouble();
    final porcentaje = porPasos > unidad.installationPercentage
        ? porPasos
        : unidad.installationPercentage;
    return unidad.copyWith(
      installationSteps: [...conocidos, ...otros],
      installationPercentage: porcentaje,
      installationStatus: PasosInstalacionReglas.estadoDesdePorcentaje(
        porcentaje.round(),
      ),
      installedAt: DateTime.now(),
    );
  }
}
