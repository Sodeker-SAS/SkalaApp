import 'dart:io';

import 'package:material_ui/material_ui.dart';

// Fix: la misma grilla/visor muestran fotos locales (ruta) o del backend (url).
class SeguimientoImagen extends StatelessWidget {
  const SeguimientoImagen({
    super.key,
    required this.source,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    required this.errorBuilder,
  });

  final String source;
  final BoxFit fit;
  final double? width;
  final double? height;
  final ImageErrorWidgetBuilder errorBuilder;

  bool get _isRemote =>
      source.startsWith('http://') || source.startsWith('https://');

  @override
  Widget build(BuildContext context) {
    if (_isRemote) {
      return Image.network(
        source,
        fit: fit,
        width: width,
        height: height,
        errorBuilder: errorBuilder,
        loadingBuilder: (context, child, progress) => progress == null
            ? child
            : const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }
    return Image.file(
      File(source),
      fit: fit,
      width: width,
      height: height,
      errorBuilder: errorBuilder,
    );
  }
}
