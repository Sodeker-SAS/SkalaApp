import 'dart:convert';

import 'package:skala/core/error/app_exception.dart';
import 'package:skala/domian/entities/firma_digital.dart';
import 'package:skala/domian/entities/tipo_firma_remision.dart';
import 'package:skala/domian/repositories/firma_repository.dart';

class GuardarFirmaUseCase {
  GuardarFirmaUseCase(this._repository);

  final FirmaRepository _repository;

  Future<void> call({
    required List<int> pngBytes,
    required DateTime fecha,
    required TipoFirmaRemision tipo,
  }) {
    if (pngBytes.isEmpty) {
      throw const ValidationException('No se pudo exportar la firma');
    }

    // Fix: un solo punto de conversión; local y API consumen el mismo base64.
    final firma = FirmaDigital(base64Png: base64Encode(pngBytes), fecha: fecha);

    return _repository.guardarFirma(firma, tipo);
  }
}
