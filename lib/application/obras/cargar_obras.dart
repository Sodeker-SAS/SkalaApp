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
    final allObras = await _repository.fetchObras();
    // Fix: solo obras con remisiones asignadas (total_remisiones > 0).
    final obras = allObras.where((obra) => obra.totalRemisiones > 0).toList();
    _logger.info(
      'Obras cargadas: ${obras.length} con remisiones (de ${allObras.length})',
      tag: 'Obras',
    );
    return obras;
  }
}
