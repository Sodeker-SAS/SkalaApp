import 'package:skala/core/error/app_exception.dart';
import 'package:skala/domain/repositories/etiqueta_repository.dart';
import 'package:skala/domain/services/porcentaje_instalacion_reglas.dart';

/// Fix: POST /etiqueta/{codigo}/porcentaje-instalacion; API espera 0–100.
class EnviarPorcentajeInstalacionUseCase {
  EnviarPorcentajeInstalacionUseCase(this._repository);

  final EtiquetaRepository _repository;

  Future<void> call({
    required String codigoEtiqueta,
    required double porcentaje,
  }) {
    final codigo = codigoEtiqueta.trim();
    if (codigo.isEmpty) {
      throw const ValidationException(
        'Código de etiqueta obligatorio para enviar el porcentaje',
      );
    }

    // Fix: UI usa fracción 0–1; el body de la doc usa porcentaje_instalacion 0–100.
    final porcentajeApi = PorcentajeInstalacionReglas.porcentajeEntero(
      porcentaje,
    ).toDouble();

    return _repository.actualizarPorcentajeInstalacion(
      codigo: codigo,
      porcentaje: porcentajeApi,
    );
  }
}
