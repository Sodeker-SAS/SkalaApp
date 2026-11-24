import 'package:material_ui/material_ui.dart';
import 'package:skala/domain/entities/pieza_obra.dart';
import 'package:skala/presentation/widgets/app_alert_dialog.dart';

// Refactor: diálogos del escáner fuera de scaner_page.dart (≤300 líneas).
class ScanerAlertas {
  const ScanerAlertas._();

  static String _pieceLabel(PiezaObra piece) =>
      'La pieza ${piece.piece}/${piece.totalPieces} de la OP '
      '${piece.productionOrder}';

  // Fix: pieza ya recibida en obra (o guardada en local pendiente de firma).
  static Future<void> yaRecibida(
    BuildContext context,
    PiezaObra piece, {
    bool pendingSignature = false,
  }) {
    final pieceLabel = _pieceLabel(piece);
    return AppAlertDialog.showMensaje(
      context: context,
      titulo: 'Pieza ya recibida',
      mensaje: pendingSignature
          ? '$pieceLabel ya fue registrada y está pendiente de la firma '
                'RECIBIDO POR.'
          : '$pieceLabel ya fue recibida en obra.',
      botonTexto: 'OK',
    );
  }

  // Fix: instalar exige estado_recibe_obra == 1.
  static Future<void> noRecibida(BuildContext context, PiezaObra piece) {
    return AppAlertDialog.showMensaje(
      context: context,
      titulo: 'Pieza no recibida',
      mensaje:
          '${_pieceLabel(piece)} aún no ha sido recibida en obra. '
          'Debe recibirse antes de instalarla.',
      botonTexto: 'OK',
    );
  }
}
