import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/data/noconformidades/datasources/novedad_instalacion_local_datasource.dart';
import 'package:skala/data/noconformidades/datasources/novedad_instalacion_remote_datasource.dart';
import 'package:skala/domain/entities/noconformidad/novedad_instalacion.dart';
import 'package:skala/domain/entities/seguimiento/seguimiento_adjunto.dart';
import 'package:skala/domain/repositories/novedad_instalacion_repository.dart';

class NovedadInstalacionRepositoryImpl implements NovedadInstalacionRepository {
  NovedadInstalacionRepositoryImpl(
    this._remote, {
    NovedadInstalacionLocalDatasource? local,
    AppLogger? logger,
  }) : _local = local,
       _logger = logger ?? AppLogger.instance;

  static const _tag = 'NovedadInstalacionRepo';

  final NovedadInstalacionRemoteDatasource _remote;
  final NovedadInstalacionLocalDatasource? _local;
  final AppLogger _logger;

  // Fix: con red se guarda en SQLite; sin red/sesión se lee de ahí. Si no hay
  // nada guardado se relanza el error original (el use case ya lo maneja,
  // incluido el 429).
  @override
  Future<List<NovedadInstalacion>> fetchByProductionOrder(
    String productionOrder,
  ) async {
    final local = _local;
    try {
      final items = await _remote.fetchByProductionOrder(productionOrder);
      if (local != null) {
        try {
          await local.replaceByProductionOrder(productionOrder, items);
        } on StorageException catch (e) {
          _logger.warning(
            'NC remotas de la OP $productionOrder OK pero cache falló: $e',
            tag: _tag,
          );
        }
      }
      return items;
    } on AppException catch (e) {
      if (local == null || (e is! NetworkException && e is! AuthException)) {
        rethrow;
      }
      final cached = await local.fetchByProductionOrder(productionOrder);
      if (cached.isEmpty) rethrow;
      _logger.info(
        'NC de la OP $productionOrder desde cache local ($e)',
        tag: _tag,
      );
      return cached;
    }
  }

  // Fix: sin cache; las imágenes se ven por url y requieren red igualmente.
  @override
  Future<List<SeguimientoAdjunto>> fetchAttachments(int novedadCode) =>
      _remote.fetchAttachments(novedadCode);
}
