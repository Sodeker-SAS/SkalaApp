import 'package:material_ui/material_ui.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/theme/app_text_style.dart';

/// Refactor: estilos y paddings compartidos por los diálogos de
/// AppAlertDialog, extraídos para bajar app_alert_dialog.dart de las 300 líneas.
class AppAlertDialogStyles {
  AppAlertDialogStyles._();

  static const Color fondoBlanco = Colors.white;

  /// Tamaño base de todos los títulos. Con escala: `tituloFontSize * fontScale`.
  static const double tituloFontSize = AppFontSizes.title;

  /// Tamaño base de todos los mensajes/contenido. Con escala: `contenidoFontSize * fontScale`.
  static const double contenidoFontSize = AppFontSizes.body;

  /// Tamaño base de los botones en diálogos con escala responsive.
  static const double botonFontSize = AppFontSizes.caption;

  /// Color por defecto del botón cancelar en diálogos de confirmación.
  static const Color cancelarColorDefault = Color(0xFFf06548);

  static const EdgeInsets insetPadding = EdgeInsets.symmetric(
    horizontal: 28,
    vertical: 24,
  );
  static const EdgeInsets contentPadding = EdgeInsets.fromLTRB(24, 12, 24, 8);
  static const EdgeInsets actionsPadding = EdgeInsets.fromLTRB(20, 4, 20, 20);
  static const double espacioEntreBotones = 16;
  static const double borderRadiusDefault = 16;

  static ShapeBorder formaDialogo({
    double borderRadius = borderRadiusDefault,
  }) =>
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(borderRadius));

  static double tituloEscalado(
    double fontScale, {
    double? override,
    bool escalar = true,
  }) {
    final base = override ?? tituloFontSize;
    return escalar ? base * fontScale : base;
  }

  static double contenidoEscalado(
    double fontScale, {
    double? override,
    bool escalar = true,
  }) {
    final base = override ?? contenidoFontSize;
    return escalar ? base * fontScale : base;
  }

  static TextStyle estiloTitulo(
    double fontScale, {
    double? override,
    bool escalar = true,
  }) => TextStyle(
    fontSize: tituloEscalado(fontScale, override: override, escalar: escalar),
    fontWeight: FontWeight.bold,
    color: AppColors.textBlack,
  );

  static TextStyle estiloContenido(
    double fontScale, {
    double? override,
    bool escalar = true,
  }) => TextStyle(
    fontSize: contenidoEscalado(
      fontScale,
      override: override,
      escalar: escalar,
    ),
    color: AppColors.textBlack,
  );

  static ButtonStyle estiloBotonElevado({
    required Color backgroundColor,
    Color? foregroundColor,
  }) => ElevatedButton.styleFrom(
    backgroundColor: backgroundColor,
    foregroundColor: foregroundColor ?? AppColors.colortextofondo,
    shape: RoundedRectangleBorder(borderRadius: AppBorderRadius.circular),
  );
}
