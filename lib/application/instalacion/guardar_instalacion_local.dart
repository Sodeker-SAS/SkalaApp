import 'package:skala/core/error/app_exception.dart';
import 'package:skala/domain/entities/instalacion.dart';
import 'package:skala/domain/repositories/instalacion_repository.dart';
import 'package:skala/domain/services/porcentaje_instalacion_reglas.dart';

// Fix: "Registrar" un paso solo guarda el % y las fechas en local (sin POST ni
// cola); el envío al backend lo hace "Guardar instalación".
class GuardarInstalacionLocalUseCase {
  GuardarInstalacionLocalUseCase(this._repository);

  final InstalacionRepository _repository;

  Future<void> call({
    required String obra,
    required double porcentaje,
    List<DateTime?> fechasPasos = const [],
    Set<int>? pasosGuardados,
  }) {
    final obraLimpia = obra.trim();
    if (obraLimpia.isEmpty) {
      throw const ValidationException('La obra es obligatoria para guardar');
    }
    return _repository.guardarInstalacion(
      Instalacion(
        obra: obraLimpia,
        porcentaje: PorcentajeInstalacionReglas.normalizar(porcentaje),
        fechasPasos: fechasPasos,
        // Fix: registrar/revertir conserva los pasos ya guardados.
        pasosGuardados: pasosGuardados,
      ),
    );
  }
}
