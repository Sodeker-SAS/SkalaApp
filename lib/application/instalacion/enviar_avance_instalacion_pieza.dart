import 'package:skala/core/error/app_exception.dart';
import 'package:skala/domain/entities/avance_instalacion_pieza.dart';
import 'package:skala/domain/repositories/instalacion_pieza_repository.dart';
import 'package:skala/domain/services/pasos_instalacion_reglas.dart';
import 'package:skala/domain/services/porcentaje_instalacion_reglas.dart';

/// Fix: arma el avance por pieza (%, estado y pasos) para
/// POST /orden-produccion/{op}/pieza/{pieza}/porcentaje-instalacion.
class EnviarAvanceInstalacionPiezaUseCase {
  EnviarAvanceInstalacionPiezaUseCase(this._repository);

  final InstalacionPiezaRepository _repository;

  AvanceInstalacionPieza construir({
    required String productionOrder,
    required int piece,
    required double porcentaje,
    required Set<int> completedSteps,
  }) {
    final op = productionOrder.trim();
    if (op.isEmpty || piece <= 0) {
      throw const ValidationException(
        'OP y pieza obligatorias para enviar el porcentaje',
      );
    }
    // Fix: UI usa fracción 0–1; el API espera 0–100.
    final entero = PorcentajeInstalacionReglas.porcentajeEntero(porcentaje);
    return AvanceInstalacionPieza(
      productionOrder: op,
      piece: piece,
      percentage: entero.toDouble(),
      status: PasosInstalacionReglas.estadoDesdePorcentaje(entero),
      steps: PasosInstalacionReglas.procesoDesdePasos(completedSteps),
    );
  }

  Future<void> call(AvanceInstalacionPieza avance) =>
      _repository.enviarAvance(avance);
}
