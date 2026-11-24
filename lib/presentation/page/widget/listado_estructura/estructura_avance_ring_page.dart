import 'package:material_ui/material_ui.dart';
import 'package:skala/presentation/utils/build_context_extension.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/utils/porcentaje_format_utils.dart';

class EstructuraAvanceRingPage extends StatelessWidget {
  const EstructuraAvanceRingPage({
    super.key,
    required this.porcentaje,
    required this.color,
  });

  final double porcentaje;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final fontScale = context.fontScale;
    final valor = porcentaje.clamp(0.0, 1.0);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: 62,
          height: 62,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 62,
                height: 62,
                child: CircularProgressIndicator(
                  value: valor,
                  strokeWidth: 5,
                  backgroundColor: color.withValues(alpha: 0.14),
                  color: color,
                  strokeCap: StrokeCap.round,
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    porcentajeTexto(porcentaje),
                    style: TextStyle(
                      fontSize: 13 * fontScale,
                      fontWeight: FontWeight.w800,
                      color: color,
                      height: 1,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Icon(
          Icons.arrow_forward_ios_rounded,
          size: 25,
          color: AppColors.textGrey,
        ),
      ],
    );
  }
}
