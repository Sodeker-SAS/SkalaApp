import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domain/entities/obra.dart';
import 'package:skala/domain/repositories/obra_repository.dart';

/// Fix: obra en cache por su consecutivo (codigo_obra de la pieza escaneada);
/// null si no está o falla la lectura (la navegación sigue sin la obra).
class BuscarObraPorCodigoUseCase {
  BuscarObraPorCodigoUseCase(this._repository, {AppLogger? logger})
    : _logger = logger ?? AppLogger.instance;

  final ObraRepository _repository;
  final AppLogger _logger;

  Future<Obra?> call(String obraCode) async {
    final code = obraCode.trim();
    if (code.isEmpty) return null;
    try {
      final obra = await _repository.findCachedByCode(code);
      if (obra == null) {
        _logger.warning('Obra $code no está en cache', tag: 'Obras');
      }
      return obra;
    } on AppException catch (e) {
      _logger.warning('No se pudo buscar la obra $code: $e', tag: 'Obras');
      return null;
    }
  }
}
