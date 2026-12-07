import 'package:material_ui/material_ui.dart';
import 'package:skala/presentation/utils/build_context_extension.dart';
import 'package:skala/presentation/theme/app_color.dart';

class SeccionTitulo extends StatelessWidget {
  const SeccionTitulo({
    super.key,
    required this.icon,
    required this.titulo,
    required this.iconBg,
  });

  final IconData icon;
  final String titulo;
  final Color iconBg;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
          child: Icon(icon, size: 16, color: AppColors.secondary),
        ),
        const SizedBox(width: 8),
        Text(
          titulo,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 15 * context.fontScale,
            color: AppColors.primary,
          ),
        ),
      ],
    );
  }
}
