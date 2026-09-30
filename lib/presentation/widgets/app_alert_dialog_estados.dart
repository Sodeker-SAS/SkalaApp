import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:skala/presentation/utils/build_context_extension.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/widgets/app_alert_dialog_styles.dart';

/// Refactor: diálogos de estado (carga, procesando, éxito) de AppAlertDialog,
/// extraídos para bajar app_alert_dialog.dart de las 300 líneas.
class AppAlertDialogEstados {
  AppAlertDialogEstados._();

  static Widget cargaConAnillo({
    required double fontScale,
    required String titulo,
    required String subtitulo,
  }) {
    return AlertDialog(
      backgroundColor: AppAlertDialogStyles.fondoBlanco,
      surfaceTintColor: Colors.transparent,
      insetPadding: AppAlertDialogStyles.insetPadding,
      contentPadding: AppAlertDialogStyles.contentPadding,
      shape: AppAlertDialogStyles.formaDialogo(),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Column(
            children: [
              SizedBox(
                width: 100,
                height: 100,
                child: Center(
                  child: SizedBox(
                    width: 86,
                    height: 86,
                    child: CircularProgressIndicator(
                      strokeWidth: 4,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(titulo, style: AppAlertDialogStyles.estiloTitulo(fontScale)),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            subtitulo,
            style: AppAlertDialogStyles.estiloContenido(fontScale),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  static void showCargaBloqueante({
    required BuildContext context,
    required double fontScale,
    required String titulo,
    required String subtitulo,
    bool useRootNavigator = false,
  }) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      useRootNavigator: useRootNavigator,
      builder: (_) => cargaConAnillo(
        fontScale: fontScale,
        titulo: titulo,
        subtitulo: subtitulo,
      ),
    );
  }

  static Widget procesando({required String titulo, required String mensaje}) {
    return AlertDialog(
      backgroundColor: AppAlertDialogStyles.fondoBlanco,
      surfaceTintColor: Colors.transparent,
      insetPadding: AppAlertDialogStyles.insetPadding,
      contentPadding: AppAlertDialogStyles.contentPadding,
      shape: AppAlertDialogStyles.formaDialogo(),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Column(
            children: [
              SvgPicture.asset(
                'assets/icons/confirma.svg',
                width: 100,
                height: 100,
              ),
              const SizedBox(height: 16),
              Text(
                titulo,
                style: AppAlertDialogStyles.estiloTitulo(1, escalar: false),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            mensaje,
            style: AppAlertDialogStyles.estiloContenido(1, escalar: false),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  static void showProcesando({
    required BuildContext context,
    required String titulo,
    required String mensaje,
  }) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => procesando(titulo: titulo, mensaje: mensaje),
    );
  }

  static Widget exito({
    required double fontScale,
    required String titulo,
    required String mensaje,
  }) {
    return AlertDialog(
      backgroundColor: AppAlertDialogStyles.fondoBlanco,
      surfaceTintColor: Colors.transparent,
      insetPadding: AppAlertDialogStyles.insetPadding,
      contentPadding: AppAlertDialogStyles.contentPadding,
      shape: AppAlertDialogStyles.formaDialogo(),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 100 * fontScale,
            height: 100 * fontScale,
            child: SvgPicture.asset(
              'assets/icons/confirma.svg',
              width: 100 * fontScale,
              height: 100 * fontScale,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(height: 16),
          Text(titulo, style: AppAlertDialogStyles.estiloTitulo(fontScale)),
          const SizedBox(height: 16),
          Text(
            mensaje,
            style: AppAlertDialogStyles.estiloContenido(fontScale),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  /// Muestra animación de guardado y cierra automáticamente tras [duracion].
  static Future<void> showGuardandoTemporal({
    required BuildContext context,
    String titulo = 'Guardando',
    String? mensaje,
    Duration duracion = const Duration(seconds: 3),
  }) async {
    if (!context.mounted) return;

    final navigator = Navigator.of(context, rootNavigator: true);
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      useRootNavigator: true,
      builder: (dialogContext) {
        final fs = dialogContext.fontScale;
        return cargaConAnillo(
          fontScale: fs,
          titulo: titulo,
          subtitulo: mensaje ?? 'Guardado correctamente',
        );
      },
    );

    await Future<void>.delayed(duracion);

    if (!context.mounted) return;
    if (navigator.canPop()) {
      navigator.pop();
    }
  }
}
