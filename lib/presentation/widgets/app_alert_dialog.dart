import 'package:material_ui/material_ui.dart';
import 'package:skala/presentation/widgets/app_alert_dialog_estados.dart';
import 'package:skala/presentation/widgets/app_alert_dialog_mensajes.dart';
import 'package:skala/presentation/widgets/app_alert_dialog_styles.dart';

/// Diálogos centralizados de la aplicación.
///
/// Refactor: implementación partida en app_alert_dialog_styles.dart (estilos
/// compartidos), app_alert_dialog_mensajes.dart (mensaje/confirmación) y
/// app_alert_dialog_estados.dart (carga/procesando/éxito) para bajar de las
/// 300 líneas. Esta clase queda como fachada delgada: la API pública
/// (AppAlertDialog.showXxx(...)) no cambia para las pantallas que ya la usan.
class AppAlertDialog {
  AppAlertDialog._();

  static const double tituloFontSize = AppAlertDialogStyles.tituloFontSize;
  static const double contenidoFontSize =
      AppAlertDialogStyles.contenidoFontSize;
  static const double botonFontSize = AppAlertDialogStyles.botonFontSize;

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
  }) => AppAlertDialogMensajes.showMensaje(
    context: context,
    titulo: titulo,
    mensaje: mensaje,
    botonColor: botonColor,
    fontScale: fontScale,
    iconSize: iconSize,
    titleFontSize: titleFontSize,
    contentFontSize: contentFontSize,
    buttonWidth: buttonWidth,
    borderRadius: borderRadius,
    botonTexto: botonTexto,
    iconAsset: iconAsset,
  );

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
  }) => AppAlertDialogMensajes.showConfirmacion(
    context: context,
    titulo: titulo,
    mensaje: mensaje,
    cancelarTexto: cancelarTexto,
    confirmarTexto: confirmarTexto,
    cancelarColor: cancelarColor,
    confirmarColor: confirmarColor,
    fontScale: fontScale,
    buttonWidth: buttonWidth,
    buttonWidthFromScreen: buttonWidthFromScreen,
    iconAsset: iconAsset,
    iconWidth: iconWidth,
    iconHeight: iconHeight,
    titleFontSize: titleFontSize,
    contentFontSize: contentFontSize,
    onCancelExtra: onCancelExtra,
  );

  static Future<bool?> showConfirmacionTexto({
    required BuildContext context,
    required String titulo,
    required String mensaje,
    String cancelarTexto = 'Cancelar',
    String confirmarTexto = 'Confirmar',
  }) => AppAlertDialogMensajes.showConfirmacionTexto(
    context: context,
    titulo: titulo,
    mensaje: mensaje,
    cancelarTexto: cancelarTexto,
    confirmarTexto: confirmarTexto,
  );

  static Future<void> showError({
    required BuildContext context,
    required String titulo,
    required String mensaje,
    double? fontScale,
    String botonTexto = 'Aceptar',
  }) => AppAlertDialogMensajes.showError(
    context: context,
    titulo: titulo,
    mensaje: mensaje,
    fontScale: fontScale,
    botonTexto: botonTexto,
  );

  static Widget cargaConAnillo({
    required double fontScale,
    required String titulo,
    required String subtitulo,
  }) => AppAlertDialogEstados.cargaConAnillo(
    fontScale: fontScale,
    titulo: titulo,
    subtitulo: subtitulo,
  );

  static void showCargaBloqueante({
    required BuildContext context,
    required double fontScale,
    required String titulo,
    required String subtitulo,
    bool useRootNavigator = false,
  }) => AppAlertDialogEstados.showCargaBloqueante(
    context: context,
    fontScale: fontScale,
    titulo: titulo,
    subtitulo: subtitulo,
    useRootNavigator: useRootNavigator,
  );

  static Widget procesando({required String titulo, required String mensaje}) =>
      AppAlertDialogEstados.procesando(titulo: titulo, mensaje: mensaje);

  static void showProcesando({
    required BuildContext context,
    required String titulo,
    required String mensaje,
  }) => AppAlertDialogEstados.showProcesando(
    context: context,
    titulo: titulo,
    mensaje: mensaje,
  );

  static Widget exito({
    required double fontScale,
    required String titulo,
    required String mensaje,
  }) => AppAlertDialogEstados.exito(
    fontScale: fontScale,
    titulo: titulo,
    mensaje: mensaje,
  );

  static Future<void> showGuardandoTemporal({
    required BuildContext context,
    String titulo = 'Guardando',
    String? mensaje,
    Duration duracion = const Duration(seconds: 3),
  }) => AppAlertDialogEstados.showGuardandoTemporal(
    context: context,
    titulo: titulo,
    mensaje: mensaje,
    duracion: duracion,
  );
}
