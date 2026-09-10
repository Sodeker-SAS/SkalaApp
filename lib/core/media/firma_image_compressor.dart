import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:skala/core/logging/app_logger.dart';

class FirmaImageCompressor {
  FirmaImageCompressor._();

  static const int _maxWidth = 500;
  static const int _jpegQuality = 75;

  static Uint8List comprimir(Uint8List pngBytes) {
    try {
      final decoded = img.decodePng(pngBytes);
      if (decoded == null) {
        AppLogger.instance.warning(
          'No se pudo decodificar el PNG de la firma; se guarda sin comprimir',
          tag: 'Firma',
        );
        return pngBytes;
      }

      final resized = decoded.width > _maxWidth
          ? img.copyResize(decoded, width: _maxWidth)
          : decoded;

      return Uint8List.fromList(img.encodeJpg(resized, quality: _jpegQuality));
    } catch (e, st) {
      AppLogger.instance.error(
        'Error comprimiendo firma; se guarda sin comprimir',
        error: e,
        stackTrace: st,
        tag: 'Firma',
      );
      return pngBytes;
    }
  }
}
