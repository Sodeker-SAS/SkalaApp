import 'package:flutter/material.dart';
import 'package:skala/core/build_context_extension.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/utils/menu_hero_item.dart';

/// Tarjeta hero reutilizable del menú; solo cambia [MenuHeroItem] para nuevas opciones.
class MenuHeroTile extends StatelessWidget {
  const MenuHeroTile({super.key, required this.item});

  final MenuHeroItem item;

  @override
  Widget build(BuildContext context) {
    final fontScale = context.fontScale;
    final gradientStart = item.gradientStart ?? AppColors.primary;
    final gradientEnd = item.gradientEnd ?? AppColors.secondary;
    final accentColor = item.accentColor ?? AppColors.success;

    return Material(
      elevation: 8,
      shadowColor: gradientStart.withValues(alpha: 0.35),
      borderRadius: AppBorderRadius.circular,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: item.onTap,
        // Fix: Column con mainAxisSize.min crece con fontScale; antes height fija + Spacer
        // desbordaba ~22px cuando los textos escalaban en pantallas estrechas.
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 210),
          child: Ink(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [gradientStart, gradientEnd],
              ),
              borderRadius: AppBorderRadius.circular,
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: -30,
                  bottom: -30,
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.06),
                    ),
                  ),
                ),
                Positioned(
                  right: 8,
                  bottom: 0,
                  top: 0,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _BuildingSilhouette(
                        icon: item.icon,
                        height: 90,
                        opacity: 0.07,
                      ),
                      const SizedBox(width: 4),
                      _BuildingSilhouette(
                        icon: item.icon,
                        height: 120,
                        opacity: 0.1,
                      ),
                      const SizedBox(width: 4),
                      _BuildingSilhouette(
                        icon: item.icon,
                        height: 75,
                        opacity: 0.06,
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _MenuHeroIcon(icon: item.icon),
                      const SizedBox(height: 18),
                      Text(
                        item.title,
                        style: TextStyle(
                          fontSize: 26 * fontScale,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        width: 28,
                        height: 3,
                        decoration: BoxDecoration(
                          color: accentColor,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        item.subtitle,
                        style: TextStyle(
                          fontSize: 13 * fontScale,
                          color: Colors.white.withValues(alpha: 0.9),
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: AppBorderRadius.circular,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              item.buttonLabel,
                              style: TextStyle(
                                fontSize: 14 * fontScale,
                                fontWeight: FontWeight.w600,
                                color: gradientStart,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Icon(
                              Icons.arrow_forward_rounded,
                              size: 18 * fontScale,
                              color: gradientStart,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuHeroIcon extends StatelessWidget {
  const _MenuHeroIcon({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: Colors.white, size: 24),
    );
  }
}

class _BuildingSilhouette extends StatelessWidget {
  const _BuildingSilhouette({
    required this.icon,
    required this.height,
    required this.opacity,
  });

  final IconData icon;
  final double height;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Icon(
      icon,
      size: height,
      color: Colors.white.withValues(alpha: opacity),
    );
  }
}
