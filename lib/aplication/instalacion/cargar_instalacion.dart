import 'package:skala/domian/repositories/instalacion_repository.dart';

class CargarInstalacionUseCase {
  CargarInstalacionUseCase(this._repository);

  final InstalacionRepository _repository;

  // Fix: null = sin guardado local; el controller puede caer al % de la estructura.
  Future<double?> call(String obra) async {
    final instalacion = await _repository.leerInstalacion(obra.trim());
    return instalacion?.porcentaje;
  }
}
