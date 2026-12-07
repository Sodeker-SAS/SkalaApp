import 'dart:convert';
import 'dart:typed_data';

import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/media/firma_image_compressor.dart';
import 'package:skala/domain/entities/firma_digital.dart';
import 'package:skala/domain/entities/tipo_firma_remision.dart';
import 'package:skala/domain/repositories/firma_repository.dart';

class GuardarFirmaUseCase {
  GuardarFirmaUseCase(this._repository);

  final FirmaRepository _repository;

  Future<Uint8List> call({
    required Uint8List pngBytes,
    required DateTime fecha,
    required TipoFirmaRemision tipo,
  }) async {
    if (pngBytes.isEmpty) {
      throw const ValidationException('No se pudo exportar la firma');
    }

    final compressed = FirmaImageCompressor.comprimir(pngBytes);

    final firma = FirmaDigital(
      firmaB64: base64Encode(compressed),
      fecha: fecha,
    );

    await _repository.guardarFirma(firma, tipo);
    return compressed;
  }
}
