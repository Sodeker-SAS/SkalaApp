import 'package:material_ui/material_ui.dart';
import 'package:skala/presentation/utils/build_context_extension.dart';
import 'package:skala/presentation/theme/app_color.dart';

class NoconfomidadEstadoVacioPage extends StatelessWidget {
  const NoconfomidadEstadoVacioPage({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.titulo,
    required this.mensaje,
    required this.iconBg,
  });

  final IconData icon;
  final Color iconColor;
  final String titulo;
  final String mensaje;
  final Color iconBg;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
              child: Icon(icon, size: 34, color: iconColor),
            ),
            const SizedBox(height: 16),
            Text(
              titulo,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 17 * context.fontScale,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              mensaje,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textGrey,
                fontSize: 14 * context.fontScale,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
