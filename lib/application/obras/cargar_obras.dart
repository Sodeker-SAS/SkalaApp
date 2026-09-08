import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domian/entities/obra.dart';
import 'package:skala/domian/repositories/obra_repository.dart';

class CargarObrasUseCase {
  CargarObrasUseCase(this._repository, {AppLogger? logger})
    : _logger = logger ?? AppLogger.instance;

  final ObraRepository _repository;
  final AppLogger _logger;

  // Fix: tamaño de página para scroll infinito del listado (UI pagina en controller).
  static const int pageSize = 20;

  Future<List<Obra>> call() async {
    final obras = await _repository.fetchObras();
    _logger.info('Obras cargadas: ${obras.length}', tag: 'Obras');
    return obras;
  }
}
