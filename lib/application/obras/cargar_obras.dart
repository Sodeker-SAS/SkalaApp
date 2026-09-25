import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domain/entities/obra.dart';
import 'package:skala/domain/repositories/obra_repository.dart';

class CargarObrasUseCase {
  CargarObrasUseCase(this._repository, {AppLogger? logger})
    : _logger = logger ?? AppLogger.instance;

  final ObraRepository _repository;
  final AppLogger _logger;

  // Fix: tamaño de página para scroll infinito del listado (UI pagina en controller).
  static const int pageSize = 20;

  Future<List<Obra>> call() async {
    final obras = await _repository.fetchObras();
    final conRemisiones = obras
        .where((obra) => obra.totalRemisiones > 0)
        .length;
    _logger.info(
      'Obras cargadas: ${obras.length} ($conRemisiones con remisiones)',
      tag: 'Obras',
    );
    return obras;
  }
}
