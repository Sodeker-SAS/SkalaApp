import 'package:material_ui/material_ui.dart';
import 'package:skala/presentation/utils/build_context_extension.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';

class SubmenuRecibe extends StatelessWidget {
  const SubmenuRecibe({
    super.key,
    required this.descripcion,
    required this.titulo,
    required this.imagen,
    required this.ontap,
    required this.color,
    this.iconScale = 1,
    this.badgeCount,
  });

  final String titulo;
  final String descripcion;
  final String imagen;
  final VoidCallback ontap;
  final Color color;
  final double iconScale;
  final int? badgeCount;
  @override
  Widget build(BuildContext context) {
    final badgeCount = this.badgeCount;

    return Material(
      elevation: 8,
      borderRadius: AppBorderRadius.circular,
      // Fix: sin clip la franja lateral no respetaba las esquinas redondeadas de la tarjeta.
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: 140,
        child: InkWell(
          onTap: ontap,
          child: Stack(
            children: [
              // Fix: en Row sin stretch el Container sin hijo colapsaba a altura 0; Positioned llena la tarjeta.
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width: 10,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: const BorderRadius.only(
                      topLeft: AppBorderRadius.radius,
                      bottomLeft: AppBorderRadius.radius,
                    ),
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const SizedBox(width: 15),
                  Padding(
                    padding: const EdgeInsets.only(left: 10, right: 20),
                    child: Container(
                      width: 80,
                      height: 80,
                      clipBehavior: Clip.antiAlias,
                      // Fix: fondo suave + PNG teñido con `color`; `iconScale` compensa padding distinto entre assets.
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Transform.scale(
                          scale: iconScale,
                          child: Image.asset(
                            imagen,
                            color: color,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          titulo,
                          style: TextStyle(
                            color: AppColors.textBlack,
                            fontSize: 16 * context.fontScale,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 5),
                        Container(
                          width: 20,
                          height: 2,
                          decoration: BoxDecoration(color: color),
                        ),
                        SizedBox(height: 5),
                        Text(
                          descripcion,
                          style: TextStyle(fontSize: 12 * context.fontScale),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 15, left: 15),
                    child: Container(
                      width: 45,
                      height: 45,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: Icon(
                        Icons.arrow_forward_ios_rounded,
                        color: color,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
              // Fix: badge rojo opcional para destacar conteos pendientes sin mezclar consultas de datos en la UI.
              if (badgeCount != null && badgeCount > 0)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    width: 24,
                    height: 24,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.danger,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '$badgeCount',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11 * context.fontScale,
                        fontWeight: FontWeight.w700,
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
