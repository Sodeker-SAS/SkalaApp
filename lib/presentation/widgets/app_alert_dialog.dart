import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:skala/core/build_context_extension.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';

/// Diálogos centralizados de la aplicación.
class AppAlertDialog {
  AppAlertDialog._();

  static const Color _fondoBlanco = Colors.white;

  /// Tamaño base de todos los títulos. Con escala: `tituloFontSize * fontScale`.
  static const double tituloFontSize = 20;

  /// Tamaño base de todos los mensajes/contenido. Con escala: `contenidoFontSize * fontScale`.
  static const double contenidoFontSize = 14;

  /// Tamaño base de los botones en diálogos con escala responsive.
  static const double botonFontSize = 12;

  /// Color por defecto del botón cancelar en diálogos de confirmación.
  static const Color _cancelarColorDefault = Color(0xFFf06548);

  // Fix: padding, radio y separación uniformes en todos los diálogos.
  static const EdgeInsets _insetPadding = EdgeInsets.symmetric(
    horizontal: 28,
    vertical: 24,
  );
  static const EdgeInsets _contentPadding = EdgeInsets.fromLTRB(24, 12, 24, 8);
  static const EdgeInsets _actionsPadding = EdgeInsets.fromLTRB(20, 4, 20, 20);
  static const double _espacioEntreBotones = 16;
  static const double _borderRadiusDefault = 16;

  static ShapeBorder _formaDialogo({
    double borderRadius = _borderRadiusDefault,
  }) =>
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(borderRadius));

  static double _tituloEscalado(
    double fontScale, {
    double? override,
    bool escalar = true,
  }) {
    final base = override ?? tituloFontSize;
    return escalar ? base * fontScale : base;
  }

  static double _contenidoEscalado(
    double fontScale, {
    double? override,
    bool escalar = true,
  }) {
    final base = override ?? contenidoFontSize;
    return escalar ? base * fontScale : base;
  }

  static TextStyle _estiloTitulo(
    double fontScale, {
    double? override,
    bool escalar = true,
  }) => TextStyle(
    fontSize: _tituloEscalado(fontScale, override: override, escalar: escalar),
    fontWeight: FontWeight.bold,
    color: AppColors.text1,
  );

  static TextStyle _estiloContenido(
    double fontScale, {
    double? override,
    bool escalar = true,
  }) => TextStyle(
    fontSize: _contenidoEscalado(
      fontScale,
      override: override,
      escalar: escalar,
    ),
    color: AppColors.text1,
  );

  // Refactor: esquinas de botones alineadas con AppBorderRadius (5).
  static ButtonStyle _estiloBotonElevado({
    required Color backgroundColor,
    Color? foregroundColor,
  }) => ElevatedButton.styleFrom(
    backgroundColor: backgroundColor,
    foregroundColor: foregroundColor ?? AppColors.colortextofondo,
    shape: RoundedRectangleBorder(borderRadius: AppBorderRadius.circular),
  );

  // ---------------------------------------------------------------------------
  // Mensaje informativo (icono alerta + Aceptar)
  // ---------------------------------------------------------------------------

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
        backgroundColor: _fondoBlanco,
        surfaceTintColor: Colors.transparent,
        insetPadding: _insetPadding,
        contentPadding: _contentPadding,
        actionsPadding: _actionsPadding,
        shape: _formaDialogo(borderRadius: borderRadius),
        title: Column(
          children: [
            SvgPicture.asset(iconAsset, width: iconSize, height: iconSize),
            if (escalar) const SizedBox(height: 8),
            Text(
              titulo,
              style: _estiloTitulo(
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
          style: _estiloContenido(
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
                style: _estiloBotonElevado(
                  backgroundColor: colorBoton,
                  foregroundColor: escalar
                      ? AppColors.text3
                      : AppColors.colortextofondo,
                ),
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: Text(botonTexto, style: const TextStyle(fontSize: 16)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Confirmación con botones elevados (Cancelar / acción)
  // ---------------------------------------------------------------------------

  static Future<bool?> showConfirmacion({
    required BuildContext context,
    required String titulo,
    required String mensaje,
    String cancelarTexto = 'Cancelar',
    String confirmarTexto = 'Confirmar',
    Color cancelarColor = _cancelarColorDefault,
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

    TextStyle estiloTitulo() =>
        _estiloTitulo(fs, override: titleFontSize, escalar: usarEscala);

    TextStyle estiloContenido() =>
        _estiloContenido(fs, override: contentFontSize, escalar: usarEscala);

    return showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final anchoBoton = 120.0;

        return AlertDialog(
          backgroundColor: _fondoBlanco,
          surfaceTintColor: Colors.transparent,
          insetPadding: _insetPadding,
          contentPadding: _contentPadding,
          actionsPadding: _actionsPadding,
          shape: _formaDialogo(),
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
                    style: _estiloBotonElevado(backgroundColor: cancelarColor),
                    onPressed: () {
                      onCancelExtra?.call();
                      Navigator.of(dialogContext).pop(false);
                    },
                    child: Text(
                      cancelarTexto,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: usarEscala
                            ? botonFontSize * fs
                            : botonFontSize + 2,
                        color: AppColors.colortextofondo,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: _espacioEntreBotones),
                SizedBox(
                  width: anchoBoton,
                  height: 50,
                  child: ElevatedButton(
                    style: _estiloBotonElevado(backgroundColor: colorConfirmar),
                    onPressed: () => Navigator.of(dialogContext).pop(true),
                    child: Text(
                      confirmarTexto,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: usarEscala
                            ? botonFontSize * fs
                            : botonFontSize + 2,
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

  // ---------------------------------------------------------------------------
  // Confirmación simple con TextButton (acción destructiva)
  // ---------------------------------------------------------------------------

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
        backgroundColor: _fondoBlanco,
        surfaceTintColor: Colors.transparent,
        insetPadding: _insetPadding,
        contentPadding: _contentPadding,
        actionsPadding: _actionsPadding,
        shape: _formaDialogo(),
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
              const SizedBox(width: _espacioEntreBotones),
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

  // ---------------------------------------------------------------------------
  // Diálogos de carga / procesamiento / éxito
  // ---------------------------------------------------------------------------

  static Widget cargaConAnillo({
    required double fontScale,
    required String titulo,
    required String subtitulo,
  }) {
    return AlertDialog(
      backgroundColor: _fondoBlanco,
      surfaceTintColor: Colors.transparent,
      insetPadding: _insetPadding,
      contentPadding: _contentPadding,
      shape: _formaDialogo(),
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
              Text(titulo, style: _estiloTitulo(fontScale)),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            subtitulo,
            style: _estiloContenido(fontScale),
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
      backgroundColor: _fondoBlanco,
      surfaceTintColor: Colors.transparent,
      insetPadding: _insetPadding,
      contentPadding: _contentPadding,
      shape: _formaDialogo(),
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
              Text(titulo, style: _estiloTitulo(1, escalar: false)),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            mensaje,
            style: _estiloContenido(1, escalar: false),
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
      backgroundColor: _fondoBlanco,
      surfaceTintColor: Colors.transparent,
      insetPadding: _insetPadding,
      contentPadding: _contentPadding,
      shape: _formaDialogo(),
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
          Text(titulo, style: _estiloTitulo(fontScale)),
          const SizedBox(height: 16),
          Text(
            mensaje,
            style: _estiloContenido(fontScale),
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

  /// Mensaje de error con icono dedicado.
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
