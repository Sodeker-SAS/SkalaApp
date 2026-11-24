import 'package:material_ui/material_ui.dart';

// Refactor: radio de borde estándar centralizado; un solo lugar para ajustar esquinas de la UI.
final class AppBorderRadius {
  AppBorderRadius._();

  static const double value = 5;

  static const Radius radius = Radius.circular(value);

  static const BorderRadius circular = BorderRadius.all(radius);
}
