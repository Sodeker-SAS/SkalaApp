import 'dart:typed_data';

import 'package:skala/domain/entities/noconformidad/noconformidad.dart';
import 'package:skala/domain/entities/seguimiento/seguimiento_attachment.dart';

abstract class NoconformidadRepository {
  Future<List<Noconformidad>> fetchAll();
  Future<Noconformidad?> obtenerPorOp(String op);
  Future<void> guardar(Noconformidad item);
  Future<void> enviar(
    Noconformidad item,
    List<SeguimientoAttachment> attachments,
  );
  Future<void> marcarSincronizado(String op);
  Future<void> eliminar(String op);
  Future<Uint8List> leerImagenLocal(String ruta);
}
