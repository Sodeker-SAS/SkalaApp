import 'package:flutter/material.dart';
import 'package:skala/core/build_context_extension.dart';
import 'package:skala/domain/entities/detalles_remision/detalles_remision_detalles.dart';
import 'package:skala/presentation/controller/detalles_remision_detalles_controller.dart';
import 'package:skala/presentation/page/widget/detalles_remision/detalles/detalles_catidad_recibido_page.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/theme/app_text_style.dart';

class ArticulosLista extends StatelessWidget {
  const ArticulosLista({
    super.key,
    required this.detalle,
    required this.detallesController,
    required this.esInstalador,
  });

  final DetallesRemisionDetalles detalle;
  final DetallesRemisionDetallesController detallesController;
  final bool esInstalador;

  static const _columnaAncho = 70.0;
  static const _controlAlto = 42.0;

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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'OP: ${detalle.op}',
                                style: TextStyle(
                                  fontSize: AppFontSizes.body * fontScale,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textGrey,
                                ),
                              ),
                              /* Text(
                                detalle.op,
                                style: TextStyle(
                                  fontSize: 14 * fontScale,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textBlack,
                                ),
                              ),*/
                              Text('Pieza: ${detalle.pieza}'),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            detalle.descripcion,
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
                      op: detalle.op,
                      cantidad: detalle.cantidad,
                      columnaAncho: _columnaAncho,
                      controlAlto: _controlAlto,
                      fontScale: fontScale,
                      detallesController: detallesController,
                      mostrarRecibido: esInstalador,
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
