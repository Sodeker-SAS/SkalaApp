import 'package:flutter/material.dart';
import 'package:skala/core/build_context_extension.dart';
import 'package:skala/domian/entities/listado_estructuras.dart' as entity;
import 'package:skala/presentation/page/widget/listado_estructura/estructura_avance_ring_page.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/utils/porcentaje_format_utils.dart';

class EstructuraListadoItemPage extends StatelessWidget {
  const EstructuraListadoItemPage({
    super.key,
    required this.estructura,
    required this.onTap,
  });

  final entity.ListadoEstructuras estructura;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // Fix: colorBadgePorcentaje evita colisión con el widget ListadoEstructuras del mismo archivo.
    final color = colorBadgePorcentaje(estructura.porcentajeInstalacion);
    final fontScale = context.fontScale;
    // Fix: alto/ancho/vidrio/color/ubicacion son opcionales; se omite la fila
    // cuando el dato no está disponible (ver ListadoEstructuras).
    final alto = estructura.alto;
    final ancho = estructura.ancho;
    final medidas = alto != null && ancho != null ? '$alto x $ancho m' : null;

    return Material(
      elevation: 2,
      shadowColor: Colors.black.withValues(alpha: 0.08),
      borderRadius: AppBorderRadius.circular,
      clipBehavior: Clip.antiAlias,
      color: Colors.white,
      child: InkWell(
        onTap: onTap,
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
                  padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.grid_view_rounded,
                          color: color,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              estructura.referencia,
                              style: TextStyle(
                                fontSize: 15 * fontScale,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textBlack,
                              ),
                            ),
                            const SizedBox(height: 6),
                            if (estructura.ubicacion != null)
                              _EstructurasInfoRow(
                                icon: Icons.location_on_outlined,
                                text: estructura.ubicacion!,
                              ),
                            if (medidas != null)
                              _EstructurasInfoRow(
                                icon: Icons.straighten_rounded,
                                text: medidas,
                              ),
                            if (estructura.vidrio != null)
                              _EstructurasInfoRow(
                                icon: Icons.window_outlined,
                                text: estructura.vidrio!,
                              ),
                            if (estructura.color != null)
                              _EstructurasInfoRow(
                                icon: Icons.palette_outlined,
                                text: estructura.color!,
                                maxLines: 2,
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      EstructuraAvanceRingPage(
                        porcentaje: estructura.porcentajeInstalacion,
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

class _EstructurasInfoRow extends StatelessWidget {
  const _EstructurasInfoRow({
    required this.icon,
    required this.text,
    this.maxLines = 1,
  });

  final IconData icon;
  final String text;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(icon, size: 14, color: AppColors.textGrey),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              maxLines: maxLines,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12 * context.fontScale,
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
