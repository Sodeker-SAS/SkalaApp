import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/domian/entities/firma_digital.dart';

class FirmaLocalDatasource {
  static const _keyFirmaBase64 = 'firma_digital_png';
  static const _keyFirmaFecha = 'firma_digital_fecha';

  Future<void> guardar(FirmaDigital firma) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _keyFirmaBase64,
        base64Encode(firma.pngBytes),
      );
      await prefs.setString(
        _keyFirmaFecha,
        firma.fecha.toIso8601String(),
      );
    } catch (e) {
      throw StorageException(
        'No se pudo guardar la firma',
        cause: e,
      );
    }
  }
}
