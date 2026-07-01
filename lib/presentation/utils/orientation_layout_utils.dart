// lib/presentation/utils/orientation_layout_utils.dart
import 'package:flutter/widgets.dart';
import 'package:skala/core/logging/app_logger.dart';

/// Helpers de layout tras cambios de orientación del sistema.
class OrientationLayoutUtils {
  OrientationLayoutUtils._();

  // Fix: MediaQuery de una ruta puede quedar desfasado; el viewport físico es la fuente de verdad.
  static bool esViewportPortrait() {
    final view = WidgetsBinding.instance.platformDispatcher.views.first;
    final logical = view.physicalSize / view.devicePixelRatio;
    return logical.height >= logical.width;
  }

  // Fix: esperar hasta portrait + frames extra; evita pop con tamaño landscape residual.
  static Future<void> esperarRelayoutPortrait({
    int maxFrames = 60,
    bool Function()? mounted,
  }) async {
    final binding = WidgetsBinding.instance;

    for (var i = 0; i < maxFrames; i++) {
      await binding.endOfFrame;
      if (mounted != null && !mounted()) return;
      if (esViewportPortrait()) break;

      if (i == maxFrames - 1) {
        AppLogger.instance.warning(
          'Timeout esperando relayout portrait',
          tag: 'OrientationLayout',
        );
      }
    }

    await binding.endOfFrame;
    await binding.endOfFrame;
  }
}
