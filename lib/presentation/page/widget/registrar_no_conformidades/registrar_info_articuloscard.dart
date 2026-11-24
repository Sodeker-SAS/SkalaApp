import 'package:material_ui/material_ui.dart';
import 'package:skala/presentation/utils/build_context_extension.dart';
import 'package:skala/domain/entities/noconformidad/noconformidad.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';

class InfoArticuloCard extends StatelessWidget {
  const InfoArticuloCard({
    super.key,
    required this.item,
    required this.iconBg,
    required this.cardBorder,
    required this.cardRadius,
    required this.cantArticulos,
  });

  final Noconformidad item;
  final Color iconBg;
  final Color cardBorder;
  final BorderRadius cardRadius;
  final int cantArticulos;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: cardRadius,
        border: Border.all(color: cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: iconBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.assignment_outlined,
                  color: AppColors.secondary,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.descripcion.toUpperCase(),
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14 * context.fontScale,
                        color: AppColors.primary,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: iconBg,
                            borderRadius: AppBorderRadius.circular,
                          ),
                          child: Text(
                            'OP ${item.displayOp}',
                            style: TextStyle(
                              color: AppColors.secondary,
                              fontWeight: FontWeight.w700,
                              fontSize: 11 * context.fontScale,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (item.articulos.trim().isNotEmpty) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                Icon(
                  Icons.inventory_2_outlined,
                  size: 16,
                  color: AppColors.secondary,
                ),
                const SizedBox(width: 6),
                Text(
                  'Artículos ($cantArticulos)',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13 * context.fontScale,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            /*const SizedBox(height: 6),
            Text(
              item.articulos.toUpperCase(),
              style: TextStyle(
                color: AppColors.textGrey,
                fontSize: 12 * context.fontScale,
                height: 1.35,
              ),
            ),*/
          ],
        ],
      ),
    );
  }
}
