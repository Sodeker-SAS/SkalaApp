import 'package:material_ui/material_ui.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/widgets/app_alert_dialog_styles.dart';

// Refactor: auditoría 2026-09-28 (P3-11) — botón de 50 px de alto de los
// diálogos de confirmación, extraído de app_alert_dialog_mensajes.dart.
class AppAlertDialogBoton extends StatelessWidget {
  const AppAlertDialogBoton({
    super.key,
    required this.texto,
    required this.width,
    required this.backgroundColor,
    required this.fontSize,
    required this.onPressed,
  });

  final String texto;
  final double width;
  final Color backgroundColor;
  final double fontSize;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: 50,
      child: ElevatedButton(
        style: AppAlertDialogStyles.estiloBotonElevado(
          backgroundColor: backgroundColor,
        ),
        onPressed: onPressed,
        child: Text(
          texto,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: fontSize,
            color: AppColors.colortextofondo,
          ),
        ),
      ),
    );
  }
}
