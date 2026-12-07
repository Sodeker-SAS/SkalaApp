import 'package:material_ui/material_ui.dart';
import 'package:skala/presentation/utils/build_context_extension.dart';
import 'package:skala/presentation/theme/app_color.dart';

// Fix: FAB circular del menú principal.
class MenuScanerButton extends StatelessWidget {
  const MenuScanerButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      shape: const CircleBorder(),
      color: AppColors.secondary,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 75,
          height: 75,
          child: Icon(
            Icons.qr_code_scanner,
            color: AppColors.textWhite,
            size: 28 * context.fontScale,
          ),
        ),
      ),
    );
  }
}
