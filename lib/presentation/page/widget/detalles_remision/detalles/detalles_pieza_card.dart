import 'package:material_ui/material_ui.dart';
import 'package:skala/domain/entities/pieza_obra.dart';
import 'package:skala/domain/entities/recepcion_pieza.dart';
import 'package:skala/presentation/controller/detalles_remision_detalles_controller.dart';
import 'package:skala/presentation/page/widget/detalles_remision/detalles/detalles_catidad_recibido_page.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/theme/app_text_style.dart';
import 'package:skala/presentation/utils/build_context_extension.dart';

// Fix: tarjeta por pieza en el tab Detalles (la OP se repite); CANTIDAD =
// total_etiquetas y RECIBIDO = 1 si la pieza llegó.
class DetallesPiezaCard extends StatelessWidget {
  const DetallesPiezaCard({
    super.key,
    required this.piece,
    required this.detallesController,
    required this.esInstalador,
    this.locked = false,
  });

  final PiezaObra piece;
  final DetallesRemisionDetallesController detallesController;
  final bool esInstalador;
  // Fix: remisión firmada o en estado 5 → RECIBIDO bloqueado.
  final bool locked;

  static const _columnWidth = 70.0;
  static const _controlHeight = 42.0;

  @override
  Widget build(BuildContext context) {
    final fontScale = context.fontScale;

    return Material(
      elevation: 2,
      shadowColor: Colors.black.withValues(alpha: 0.08),
      borderRadius: AppBorderRadius.circular,
      clipBehavior: Clip.antiAlias,
      color: Colors.white,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 6,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: const BorderRadius.only(
                  topLeft: AppBorderRadius.radius,
                  bottomLeft: AppBorderRadius.radius,
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'OP: ${piece.productionOrder}',
                            style: TextStyle(
                              fontSize: AppFontSizes.body * fontScale,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textGrey,
                            ),
                          ),
                          Text(
                            // Fix: una tarjeta por pieza (ej. 1/8, 2/8...).
                            'Pieza: ${piece.piece}/${piece.totalPieces}',
                          ),
                          const SizedBox(height: 4),
                          Text(
                            piece.description,
                            style: TextStyle(
                              fontSize: AppFontSizes.caption * fontScale,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textBlack,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    DetallesCatidadRecibidoPage(
                      // Fix: clave OP + pieza; el botón muestra total_etiquetas
                      // y RECIBIDO se compara contra 1 (llegó).
                      op: piece.receptionKey,
                      cantidad: piece.totalLabels,
                      expectedQuantity: RecepcionPieza.defaultExpectedQuantity,
                      columnaAncho: _columnWidth,
                      controlAlto: _controlHeight,
                      fontScale: fontScale,
                      detallesController: detallesController,
                      mostrarRecibido: esInstalador,
                      locked: locked,
                    ),
                    const SizedBox(width: 12),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
