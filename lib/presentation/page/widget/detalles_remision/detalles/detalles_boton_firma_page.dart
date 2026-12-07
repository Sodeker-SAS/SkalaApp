import 'package:material_ui/material_ui.dart';
import 'package:skala/presentation/utils/build_context_extension.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/theme/app_text_style.dart';

class DetallesBotonFirma extends StatelessWidget {
  const DetallesBotonFirma({super.key, required this.onPressed});

  final Future<void> Function() onPressed;

  @override
  Widget build(BuildContext context) {
    // Fix: Material + elevation para botón flotante sobre el scroll.
    return Material(
      elevation: 8,
      shadowColor: Colors.black.withValues(alpha: 0.2),
      borderRadius: AppBorderRadius.circular,
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        width: double.infinity,
        height: 55,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.textWhite,
            elevation: 0,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: AppBorderRadius.circular,
            ),
          ),
          onPressed: onPressed,
          child: Text(
            'FIRMAR',
            style: TextStyle(
              fontSize: AppFontSizes.subtitle * context.fontScale,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
