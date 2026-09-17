import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:skala/core/build_context_extension.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/theme/app_text_style.dart';
import 'package:skala/presentation/widgets/app_alert_dialog_styles.dart';

/// Refactor: diálogos de mensaje/confirmación/error de AppAlertDialog,
/// extraídos para bajar app_alert_dialog.dart de las 300 líneas.
class AppAlertDialogMensajes {
  AppAlertDialogMensajes._();

  // Fix: método mal tipado (showMwnsaje) y firmas desalineadas; faltaban
  // showConfirmacion/showConfirmacionTexto/showError que la fachada delega.
  static Future<void> showMensaje({
    required BuildContext context,
    required String titulo,
    required String mensaje,
    Color? botonColor,
    double? fontScale,
    double iconSize = 100,
    double? titleFontSize,
    double? contentFontSize,
    double buttonWidth = 120,
    double borderRadius = 16,
    String botonTexto = 'Aceptar',
    String iconAsset = 'assets/icons/alerta.svg',
  }) async {
    final fs = fontScale ?? context.fontScale;
    final colorBoton = botonColor ?? AppColors.primary;
    final escalar = fontScale != null;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppAlertDialogStyles.fondoBlanco,
        surfaceTintColor: Colors.transparent,
        insetPadding: AppAlertDialogStyles.insetPadding,
        contentPadding: AppAlertDialogStyles.contentPadding,
        actionsPadding: AppAlertDialogStyles.actionsPadding,
        shape: AppAlertDialogStyles.formaDialogo(borderRadius: borderRadius),
        title: Column(
          children: [
            SvgPicture.asset(iconAsset, width: iconSize, height: iconSize),
            if (escalar) const SizedBox(height: 8),
            Text(
              titulo,
              style: AppAlertDialogStyles.estiloTitulo(
                fs,
                override: titleFontSize,
                escalar: escalar,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        content: Text(
          mensaje,
          textAlign: TextAlign.center,
          style: AppAlertDialogStyles.estiloContenido(
            fs,
            override: contentFontSize,
            escalar: escalar,
          ),
        ),
        actions: [
          Center(
            child: SizedBox(
              width: buttonWidth,
              child: ElevatedButton(
                style: AppAlertDialogStyles.estiloBotonElevado(
                  backgroundColor: colorBoton,
                  foregroundColor: escalar
                      ? AppColors.textWhite
                      : AppColors.colortextofondo,
                ),
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: Text(
                  botonTexto,
                  style: const TextStyle(fontSize: AppFontSizes.subtitle),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Future<bool?> showConfirmacion({
    required BuildContext context,
    required String titulo,
    required String mensaje,
    String cancelarTexto = 'Cancelar',
    String confirmarTexto = 'Confirmar',
    Color cancelarColor = AppAlertDialogStyles.cancelarColorDefault,
    Color? confirmarColor,
    double? fontScale,
    double? buttonWidth,
    bool buttonWidthFromScreen = false,
    String? iconAsset,
    double? iconWidth,
    double? iconHeight,
    double? titleFontSize,
    double? contentFontSize,
    VoidCallback? onCancelExtra,
  }) {
    final fs = fontScale ?? context.fontScale;
    final colorConfirmar = confirmarColor ?? AppColors.primary;
    final usarEscala = fontScale != null;

    TextStyle estiloTitulo() => AppAlertDialogStyles.estiloTitulo(
      fs,
      override: titleFontSize,
      escalar: usarEscala,
    );

    TextStyle estiloContenido() => AppAlertDialogStyles.estiloContenido(
      fs,
      override: contentFontSize,
      escalar: usarEscala,
    );

    return showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        // Comportamiento preservado: ancho fijo 120 (params legacy no usados).
        final anchoBoton = buttonWidth ?? 120.0;

        return AlertDialog(
          backgroundColor: AppAlertDialogStyles.fondoBlanco,
          surfaceTintColor: Colors.transparent,
          insetPadding: AppAlertDialogStyles.insetPadding,
          contentPadding: AppAlertDialogStyles.contentPadding,
          actionsPadding: AppAlertDialogStyles.actionsPadding,
          shape: AppAlertDialogStyles.formaDialogo(),
          titleTextStyle: estiloTitulo(),
          contentTextStyle: estiloContenido(),
          title: iconAsset != null
              ? Column(
                  children: [
                    SvgPicture.asset(
                      iconAsset,
                      width: iconWidth ?? 100 * fs,
                      height: iconHeight ?? 100 * fs,
                    ),
                    Text(
                      titulo,
                      textAlign: TextAlign.center,
                      style: estiloTitulo(),
                    ),
                  ],
                )
              : Text(
                  titulo,
                  textAlign: TextAlign.center,
                  style: estiloTitulo(),
                ),
          content: Text(
            mensaje,
            textAlign: TextAlign.center,
            style: estiloContenido(),
          ),
          actions: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: anchoBoton,
                  height: 50,
                  child: ElevatedButton(
                    style: AppAlertDialogStyles.estiloBotonElevado(
                      backgroundColor: cancelarColor,
                    ),
                    onPressed: () {
                      onCancelExtra?.call();
                      Navigator.of(dialogContext).pop(false);
                    },
                    child: Text(
                      cancelarTexto,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: usarEscala
                            ? AppAlertDialogStyles.botonFontSize * fs
                            : AppAlertDialogStyles.botonFontSize + 2,
                        color: AppColors.colortextofondo,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppAlertDialogStyles.espacioEntreBotones),
                SizedBox(
                  width: anchoBoton,
                  height: 50,
                  child: ElevatedButton(
                    style: AppAlertDialogStyles.estiloBotonElevado(
                      backgroundColor: colorConfirmar,
                    ),
                    onPressed: () => Navigator.of(dialogContext).pop(true),
                    child: Text(
                      confirmarTexto,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: usarEscala
                            ? AppAlertDialogStyles.botonFontSize * fs
                            : AppAlertDialogStyles.botonFontSize + 2,
                        color: AppColors.colortextofondo,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  static Future<bool?> showConfirmacionTexto({
    required BuildContext context,
    required String titulo,
    required String mensaje,
    String cancelarTexto = 'Cancelar',
    String confirmarTexto = 'Confirmar',
  }) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppAlertDialogStyles.fondoBlanco,
        surfaceTintColor: Colors.transparent,
        insetPadding: AppAlertDialogStyles.insetPadding,
        contentPadding: AppAlertDialogStyles.contentPadding,
        actionsPadding: AppAlertDialogStyles.actionsPadding,
        shape: AppAlertDialogStyles.formaDialogo(),
        title: Text(titulo),
        content: Text(mensaje),
        actions: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(cancelarTexto),
              ),
              const SizedBox(width: AppAlertDialogStyles.espacioEntreBotones),
              TextButton(
                style: TextButton.styleFrom(foregroundColor: AppColors.danger),
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(confirmarTexto),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static Future<void> showError({
    required BuildContext context,
    required String titulo,
    required String mensaje,
    double? fontScale,
    String botonTexto = 'Aceptar',
  }) {
    return showMensaje(
      context: context,
      titulo: titulo,
      mensaje: mensaje,
      botonColor: AppColors.danger,
      fontScale: fontScale,
      iconAsset: 'assets/icons/error.svg',
      botonTexto: botonTexto,
    );
  }
}
