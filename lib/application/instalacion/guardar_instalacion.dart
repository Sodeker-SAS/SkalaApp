import 'package:skala/application/instalacion/enviar_porcentaje_instalacion.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/domian/entities/instalacion.dart';
import 'package:skala/domian/repositories/instalacion_repository.dart';
import 'package:skala/domian/services/porcentaje_instalacion_reglas.dart';

class GuardarInstalacionUseCase {
  GuardarInstalacionUseCase(this._repository, this._enviarPorcentaje);

  final InstalacionRepository _repository;
  final EnviarPorcentajeInstalacionUseCase _enviarPorcentaje;

  // Fix: local + POST API (doc porcentaje-instalacion); referencia = código etiqueta.
  Future<void> call({
    required String obra,
    required double porcentaje,
    List<DateTime?> fechasPasos = const [],
  }) async {
    final obraLimpia = obra.trim();
    if (obraLimpia.isEmpty) {
      throw const ValidationException('La obra es obligatoria para guardar');
    }

    final normalizado = PorcentajeInstalacionReglas.normalizar(porcentaje);

    await _repository.guardarInstalacion(
      Instalacion(
        obra: obraLimpia,
        porcentaje: normalizado,
        fechasPasos: fechasPasos,
      ),
    );

    await _enviarPorcentaje(
      codigoEtiqueta: obraLimpia,
      porcentaje: normalizado,
    );
  }
}
