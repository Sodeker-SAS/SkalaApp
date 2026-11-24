import 'package:material_ui/material_ui.dart';
import 'package:skala/presentation/utils/build_context_extension.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/utils/porcentaje_format_utils.dart';

/// Anillo circular de avance con porcentaje centrado.
class PorcentajeAvanceRing extends StatelessWidget {
  const PorcentajeAvanceRing({
    super.key,
    required this.porcentaje,
    this.size = 175,
    this.strokeWidth = 15,
    this.fontSize = 40,
    this.showAvanceLabel = false,
    this.centerBackgroundColor = Colors.white,
  });

  final double porcentaje;
  final double size;
  final double strokeWidth;
  final double fontSize;
  final bool showAvanceLabel;
  final Color centerBackgroundColor;

  @override
  Widget build(BuildContext context) {
    final fontScale = context.fontScale;
    final valor = porcentaje.clamp(0.0, 1.0);
    final color = colorBadgePorcentaje(porcentaje);
    final innerSize = size - (strokeWidth * 2);

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              value: valor,
              strokeWidth: strokeWidth,
              backgroundColor: color.withValues(alpha: 0.14),
              color: color,
              strokeCap: StrokeCap.round,
            ),
          ),
          if (centerBackgroundColor.a > 0)
            Container(
              width: innerSize,
              height: innerSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: centerBackgroundColor,
              ),
            ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: size * 0.085),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  porcentajeTexto(porcentaje),
                  style: TextStyle(
                    fontSize: fontSize * fontScale,
                    fontWeight: FontWeight.bold,
                    color: showAvanceLabel ? color : null,
                  ),
                ),
                if (showAvanceLabel) ...[
                  Text(
                    'AVANCE',
                    style: TextStyle(
                      fontSize: 8.5 * fontScale,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textGrey,
                      letterSpacing: 0.2,
                      height: 1.1,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
