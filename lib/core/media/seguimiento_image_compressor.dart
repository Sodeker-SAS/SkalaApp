import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:skala/core/logging/app_logger.dart';

class SeguimientoImageCompressor {
  SeguimientoImageCompressor._();

  static const int _maxWidth = 1280;
  static const int _jpegQuality = 75;

  static Uint8List comprimir(Uint8List bytes) {
    try {
      final decoded = img.decodeImage(bytes);
      if (decoded == null) {
        AppLogger.instance.warning(
          'No se pudo decodificar la imagen de seguimiento; se guarda sin comprimir',
          tag: 'Seguimiento',
        );
        return bytes;
      }

      final resized = decoded.width > _maxWidth
          ? img.copyResize(decoded, width: _maxWidth)
          : decoded;

      return Uint8List.fromList(img.encodeJpg(resized, quality: _jpegQuality));
    } catch (e, st) {
      AppLogger.instance.error(
        'Error comprimiendo imagen de seguimiento; se guarda sin comprimir',
        error: e,
        stackTrace: st,
        tag: 'Seguimiento',
      );
      return bytes;
    }
  }
}
