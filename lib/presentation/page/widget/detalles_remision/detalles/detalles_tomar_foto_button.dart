import 'package:material_ui/material_ui.dart';
import 'package:skala/presentation/utils/build_context_extension.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/theme/app_text_style.dart';

// Fix: botón de cámara bajo OBSERVACIONES; mismo estilo que LIMPIAR/RELLENAR.
class DetallesTomarFotoButton extends StatelessWidget {
  const DetallesTomarFotoButton({
    super.key,
    required this.photoCount,
    required this.onPressed,
  });

  final int photoCount;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final label = photoCount == 0 ? 'TOMAR FOTO' : 'TOMAR FOTO ($photoCount)';
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.textWhite,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: AppBorderRadius.circular),
        ),
        icon: const Icon(Icons.photo_camera_outlined, size: 18),
        label: Text(
          label,
          style: TextStyle(
            fontSize: AppFontSizes.caption * context.fontScale,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
