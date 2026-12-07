import 'package:material_ui/material_ui.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/theme/app_text_style.dart';

class TabLabel extends StatelessWidget {
  const TabLabel({
    super.key,
    required this.icon,
    required this.label,
    this.badgeCount,
    this.width,
  });

  final IconData icon;
  final String label;
  final int? badgeCount;
  // Fix: ancho fijo (1/3 de la barra) para el TabBar con scroll horizontal.
  final double? width;

  @override
  Widget build(BuildContext context) {
    return Tab(
      height: 40,
      child: SizedBox(
        width: width,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15),
            SizedBox(width: 6),
            // Fix: textos largos → puntos suspensivos en vez de overflow.
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: AppFontSizes.caption),
              ),
            ),
            if (badgeCount != null) ...[
              const SizedBox(width: 6),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.danger,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$badgeCount',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: AppFontSizes.caption,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
