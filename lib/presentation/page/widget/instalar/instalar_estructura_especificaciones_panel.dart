import 'package:flutter/material.dart';
import 'package:skala/core/build_context_extension.dart';
import 'package:skala/domian/entities/listado_estructuras.dart';
import 'package:skala/presentation/page/widget/instalar/instalar_estructura_especificacion_columna_page.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';

class InstalarEstructuraEspecificacionesPanel extends StatelessWidget {
  const InstalarEstructuraEspecificacionesPanel({
    super.key,
    required this.estructura,
  });
  final ListadoEstructuras estructura;
  @override
  Widget build(BuildContext context) {
    final fontScale = context.fontScale;
    final dividerColor = AppColors.primary.withValues(alpha: 0.08);

    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 0, 0, 0),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: AppBorderRadius.circular,
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.07),
              blurRadius: 22,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: AppBorderRadius.circular,
          child: Column(
            children: [
              ColoredBox(
                color: AppColors.background,
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: InstalarEstructuraEspecificacionColumnaPage(
                          icon: Icons.height_rounded,
                          label: 'Alto',
                          value: estructura.alto.toStringAsFixed(2),
                          unit: 'm',
                        ),
                      ),
                      _EstructuraPanelDivider(color: dividerColor),

                      _EstructuraPanelDivider(color: dividerColor),
                      Expanded(
                        child: InstalarEstructuraEspecificacionColumnaPage(
                          icon: Icons.swap_horiz_rounded,
                          label: 'Ancho',
                          value: estructura.ancho.toStringAsFixed(2),
                          unit: 'm',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Divider(height: 1, thickness: 1, color: dividerColor),
              Padding(
                padding: const EdgeInsets.fromLTRB(0, 0, 0, 0),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    //color: AppColors.primary.withValues(alpha: 0.05),
                    borderRadius: AppBorderRadius.circular,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 28,
                      vertical: 12,
                    ),
                    child: Column(
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    AppColors.primary.withValues(alpha: 0.14),
                                    AppColors.secondary.withValues(alpha: 0.1),
                                  ],
                                ),
                                borderRadius: AppBorderRadius.circular,
                              ),
                              child: Icon(
                                Icons.window,
                                size: 25,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Vidrio',
                                    style: TextStyle(
                                      fontSize: 12 * fontScale,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textGrey,
                                      letterSpacing: 0.6,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    estructura.vidrio.toUpperCase(),
                                    style: TextStyle(
                                      fontSize: 14 * fontScale,
                                      fontWeight: FontWeight.bold,

                                      height: 1.35,
                                      letterSpacing: 0.2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        Divider(height: 10, thickness: 1, color: dividerColor),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    AppColors.primary.withValues(alpha: 0.14),
                                    AppColors.secondary.withValues(alpha: 0.1),
                                  ],
                                ),
                                borderRadius: AppBorderRadius.circular,
                              ),
                              child: Icon(
                                Icons.palette_outlined,
                                size: 25,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Color y acabado',
                                    style: TextStyle(
                                      fontSize: 12 * fontScale,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textGrey,
                                      letterSpacing: 0.6,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    estructura.color.toUpperCase(),
                                    style: TextStyle(
                                      fontSize: 14 * fontScale,
                                      fontWeight: FontWeight.bold,

                                      height: 1.35,
                                      letterSpacing: 0.2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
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

class _EstructuraPanelDivider extends StatelessWidget {
  const _EstructuraPanelDivider({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: VerticalDivider(width: 1, thickness: 1, color: color),
    );
  }
}
