import 'package:material_ui/material_ui.dart';
import 'package:skala/presentation/utils/build_context_extension.dart';
import 'package:skala/presentation/widgets/app_alert_dialog.dart';

// Fix: los rechazos del backend al enviar (p. ej. 422 por un campo obligatorio
// vacío) salían en un SnackBar que se ocultaba solo y el usuario no alcanzaba a
// ver qué campo faltaba. Alerta única para todos los envíos: queda en pantalla
// hasta que el usuario la cierra y muestra el mensaje del backend tal cual.
abstract final class SendErrorAlert {
  static const String defaultTitle = 'No se pudo enviar';

  static Future<void> show(
    BuildContext context, {
    required String message,
    String title = defaultTitle,
  }) {
    return AppAlertDialog.showError(
      context: context,
      titulo: title,
      mensaje: message,
      fontScale: context.fontScale,
    );
  }
}
