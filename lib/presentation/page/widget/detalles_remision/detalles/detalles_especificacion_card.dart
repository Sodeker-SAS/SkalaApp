import 'package:material_ui/material_ui.dart';
import 'package:skala/domain/entities/especificacion_remision.dart';
import 'package:skala/presentation/controller/detalles_remision_detalles_controller.dart';
import 'package:skala/presentation/page/widget/detalles_remision/detalles/detalles_catidad_recibido_page.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/theme/app_text_style.dart';
import 'package:skala/presentation/utils/build_context_extension.dart';

// Fix: card de especificación en el tab Detalles, misma estructura y estilo
// que DetallesPiezaCard (franja, textos y columna CANTIDAD/RECIBIDO).
class DetallesEspecificacionCard extends StatelessWidget {
  const DetallesEspecificacionCard({
    super.key,
    required this.specification,
    required this.detallesController,
    required this.esInstalador,
    this.locked = false,
  });

  final EspecificacionRemision specification;
  final DetallesRemisionDetallesController detallesController;
  // Fix: RECIBIDO solo visible para el rol instalador (igual que las piezas).
  final bool esInstalador;
  // Fix: remisión firmada o en estado 5 → RECIBIDO bloqueado.
  final bool locked;

  // Fix: mismas medidas de columna que DetallesPiezaCard.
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
                            'Referencia: ${specification.reference}',
                            style: TextStyle(
                              fontSize: AppFontSizes.body * fontScale,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textGrey,
                            ),
                          ),
                          Text('Vidrio: ${specification.glass}'),
                          Text(
                            'Medidas: ${specification.length} x '
                            '${specification.width}',
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Color aluminio: ${specification.aluminumColor}',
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
                      // Fix: clave propia para no chocar con las piezas;
                      // el envío de recepción solo recorre piezas reales.
                      op: 'especificacion_${specification.reference}',
                      cantidad: specification.quantity,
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
