import 'package:skala/core/error/app_exception.dart';
import 'package:skala/domian/entities/instalacion.dart';
import 'package:skala/domian/repositories/instalacion_repository.dart';
import 'package:skala/domian/services/porcentaje_instalacion_reglas.dart';

class GuardarInstalacionUseCase {
  GuardarInstalacionUseCase(this._repository);

  final InstalacionRepository _repository;

  Future<void> call({
    required String obra,
    required double porcentaje,
    List<DateTime?> fechasPasos = const [],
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
      ),
    );
  }
}
