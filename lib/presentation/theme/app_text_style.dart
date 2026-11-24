import 'package:material_ui/material_ui.dart';
import 'package:skala/presentation/utils/build_context_extension.dart';

// Refactor: tamaños de texto estándar; un solo lugar para título/subtítulo/normal.
abstract final class AppFontSizes {
  static const double display = 28;
  static const double title = 20;
  static const double subtitle = 16;
  static const double body = 14;
  static const double caption = 12;
}

abstract final class AppTextStyles {
  static TextStyle display(BuildContext context) => TextStyle(
    fontSize: AppFontSizes.display * context.fontScale,
    fontWeight: FontWeight.w700,
  );

  static TextStyle title(BuildContext context) => TextStyle(
    fontSize: AppFontSizes.title * context.fontScale,
    fontWeight: FontWeight.w700,
  );

  static TextStyle subtitle(BuildContext context) => TextStyle(
    fontSize: AppFontSizes.subtitle * context.fontScale,
    fontWeight: FontWeight.w600,
  );

  static TextStyle body(BuildContext context) =>
      TextStyle(fontSize: AppFontSizes.body * context.fontScale);

  static TextStyle caption(BuildContext context) =>
      TextStyle(fontSize: AppFontSizes.caption * context.fontScale);
}
