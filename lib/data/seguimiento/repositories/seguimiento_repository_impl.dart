import 'dart:typed_data';

import 'package:skala/data/seguimiento/datasources/seguimiento_local_datasource.dart';
import 'package:skala/data/seguimiento/datasources/seguimiento_remote_datasource.dart';
import 'package:skala/domain/entities/seguimiento/publicacion_seguimiento.dart';
import 'package:skala/domain/entities/seguimiento/seguimiento_attachment.dart';
import 'package:skala/domain/repositories/seguimiento_repository.dart';

class SeguimientoRepositoryImpl implements SeguimientoRepository {
  SeguimientoRepositoryImpl(this._local, this._remote);

  final SeguimientoLocalDatasource _local;
  final SeguimientoRemoteDatasource _remote;
  @override
  Future<List<PublicacionSeguimiento>> fetchPublicaciones() {
    return _local.fetchPublicaciones();
  }

  @override
  Future<List<PublicacionSeguimiento>> fetchPublicacionesPorRemision(
    String codigoRemision,
  ) {
    return _local.fetchPublicacionesPorRemision(codigoRemision);
  }

  @override
  Future<PublicacionSeguimiento> guardarPublicacion(
    PublicacionSeguimiento publicacion,
  ) {
    return _local.guardarPublicacion(publicacion);
  }

  @override
  Future<void> enviarPublicacion(
    PublicacionSeguimiento publicacion,
    List<SeguimientoAttachment> attachments,
  ) async {
    await _remote.enviarPublicacion(
      projectCode: publicacion.projectCode,
      description: publicacion.texto,
      attachments: attachments,
      remisionCode: publicacion.remisionCode,
    );
    await _local.marcarSincronizado(publicacion.id);
  }

  @override
  Future<void> marcarSincronizado(String id) => _local.marcarSincronizado(id);

  @override
  Future<List<PublicacionSeguimiento>> listarGuardadas() =>
      _local.fetchPublicaciones();

  @override
  Future<void> eliminar(String id) => _local.eliminar(id);

  @override
  Future<Uint8List> leerImagenLocal(String ruta) =>
      _local.leerImagenLocal(ruta);
}
