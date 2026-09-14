import 'package:skala/domain/entities/instalacion.dart';
import 'package:skala/domain/repositories/instalacion_repository.dart';

class CargarInstalacionUseCase {
  CargarInstalacionUseCase(this._repository);

  final InstalacionRepository _repository;

  // Fix: null = sin guardado local; incluye fechas de pasos si existen.
  Future<Instalacion?> call(String obra) async {
    return _repository.leerInstalacion(obra.trim());
  }
}
