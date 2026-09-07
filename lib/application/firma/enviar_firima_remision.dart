import 'dart:convert';

import 'package:skala/core/error/app_exception.dart';
import 'package:skala/domian/entities/firma_digital.dart';
import 'package:skala/domian/entities/tipo_firma_remision.dart';
import 'package:skala/domian/repositories/firma_repository.dart';

class EnviarFirimaRemision {
  EnviarFirimaRemision(this._repository);

  final FirmaRepository _repository;

  Future<void> call({
    required String codigoRemision,
    required List<int> pngBytes,
    required TipoFirmaRemision tipo,
  }) {
    final codigo = codigoRemision.trim();
    if (codigo.isEmpty) {
      throw const ValidationException('Código de remisión obligatorio');
    }
    if (pngBytes.isEmpty) {
      throw const ValidationException('No se pudo exportar la firma');
    }

    final firma = FirmaDigital(
      base64Png: base64Encode(pngBytes),
      fecha: DateTime.now(),
    );

    return _repository.enviarFirmaRemision(
      codigoRemision: codigo,
      firma: firma,
      tipo: tipo,
    );
  }
}
