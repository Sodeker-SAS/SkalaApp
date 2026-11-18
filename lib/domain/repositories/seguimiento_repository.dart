import 'dart:typed_data';

import 'package:skala/domain/entities/seguimiento/publicacion_seguimiento.dart';
import 'package:skala/domain/entities/seguimiento/seguimiento_attachment.dart';

abstract class SeguimientoRepository {
  Future<List<PublicacionSeguimiento>> fetchPublicaciones();

  Future<List<PublicacionSeguimiento>> fetchPublicacionesPorRemision(
    String codigoRemision,
  );

  Future<PublicacionSeguimiento> guardarPublicacion(
    PublicacionSeguimiento publicacion,
  );
  Future<void> enviarPublicacion(
    PublicacionSeguimiento publicacion,
    List<SeguimientoAttachment> attachments,
  );

  Future<void> marcarSincronizado(String id);

  Future<List<PublicacionSeguimiento>> listarGuardadas();

  Future<void> eliminar(String id);

  Future<Uint8List> leerImagenLocal(String ruta);
}
