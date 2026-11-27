import 'package:skala/core/error/app_exception.dart';
import 'package:skala/domain/entities/especificacion_remision.dart';
import 'package:skala/domain/repositories/especificacion_remision_repository.dart';

// Fix: especificación para la card del tab Detalles (por remisión) y del tab
// Instalar (por obra). Devuelve null si el backend no trae ninguna.
class CargarEspecificacionRemisionUseCase {
  CargarEspecificacionRemisionUseCase(this._repository);

  final EspecificacionRemisionRepository _repository;

  Future<EspecificacionRemision?> call({
    String? obraCode,
    String? remissionCode,
  }) async {
    final obra = obraCode?.trim() ?? '';
    final remission = remissionCode?.trim() ?? '';
    if (obra.isEmpty && remission.isEmpty) {
      throw const ValidationException('Falta el código de obra o remisión');
    }
    final specifications = await _repository.fetchSpecifications(
      obraCode: obra.isEmpty ? null : obra,
      remissionCode: remission.isEmpty ? null : remission,
    );
    // Fix: las cards muestran una sola especificación; si el endpoint trae
    // varias, por ahora se usa la primera (ajustar cuando se conozca el JSON).
    return specifications.isEmpty ? null : specifications.first;
  }
}
