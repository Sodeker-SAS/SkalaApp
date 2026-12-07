import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/presentation/utils/build_context_extension.dart';
import 'package:skala/domain/entities/detalles_remision/detalles_remision_detalles.dart';
import 'package:skala/domain/entities/listado_estructuras.dart';
import 'package:skala/presentation/page/widget/listado_estructura/estructura_avance_ring_page.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/utils/porcentaje_format_utils.dart';

class DetalleOpCard extends StatelessWidget {
  const DetalleOpCard({super.key, required this.detalle, this.onAfterInstalar});

  final DetallesRemisionDetalles detalle;
  final Future<void> Function()? onAfterInstalar;

  Future<void> _abrirInstalacion(BuildContext context) async {
    final subtitle = detalle.descripcion.trim();
    await context.push(
      '/instalar',
      extra: ListadoEstructuras(
        referencia: detalle.op,
        ubicacion: subtitle.isEmpty ? null : subtitle,
        alto: detalle.alto,
        ancho: detalle.ancho,
        vidrio: detalle.vidrio,
        color: detalle.color,
        porcentajeInstalacion: detalle.porcentajeInstalacion,
      ),
    );
    if (!context.mounted) return;
    await onAfterInstalar?.call();
  }

  @override
  Widget build(BuildContext context) {
    final fontScale = context.fontScale;
    final color = colorBadgePorcentaje(detalle.porcentajeInstalacion);

    return Material(
      elevation: 1,
      shadowColor: Colors.black.withValues(alpha: 0.06),
      borderRadius: AppBorderRadius.circular,
      clipBehavior: Clip.antiAlias,
      color: AppColors.remisionBodyBackground,
      child: InkWell(
        onTap: () => _abrirInstalacion(context),
        // Fix: IntrinsicHeight acota la altura; sin él, stretch en un scroll
        // lanza "BoxConstraints forces an infinite height".
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                width: 4,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: const BorderRadius.only(
                    topLeft: AppBorderRadius.radius,
                    bottomLeft: AppBorderRadius.radius,
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.grid_view_rounded,
                          color: color,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              detalle.op,
                              style: TextStyle(
                                fontSize: 13 * fontScale,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textBlack,
                              ),
                            ),
                            const SizedBox(height: 4),
                            _DetalleOpInfoRow(
                              icon: Icons.description_outlined,
                              text: detalle.descripcion,
                            ),
                            _DetalleOpInfoRow(
                              icon: Icons.format_list_numbered_rounded,
                              text: 'Cantidad: ${detalle.cantidad}',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      // Fix: anillo con el % de instalación del artículo.
                      EstructuraAvanceRingPage(
                        porcentaje: detalle.porcentajeInstalacion,
                        color: color,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetalleOpInfoRow extends StatelessWidget {
  const _DetalleOpInfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(icon, size: 13, color: AppColors.textGrey),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11 * context.fontScale,
                color: AppColors.textGrey,
                height: 1.25,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
