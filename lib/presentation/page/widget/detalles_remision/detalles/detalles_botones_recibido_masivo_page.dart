import 'package:material_ui/material_ui.dart';
import 'package:skala/presentation/utils/build_context_extension.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/theme/app_text_style.dart';

class DetallesBotonesRecibidoMasivoPage extends StatelessWidget {
  const DetallesBotonesRecibidoMasivoPage({
    super.key,
    required this.onFillAll,
    required this.onClearAll,
    this.enabled = true,
  });

  final VoidCallback onFillAll;
  final VoidCallback onClearAll;
  // Fix: false cuando recepción ya está guardada en local.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final fontScale = context.fontScale;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
      child: Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 42,
              child: OutlinedButton.icon(
                onPressed: enabled ? onClearAll : null,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textWhite,
                  backgroundColor: AppColors.danger,
                  disabledForegroundColor: AppColors.textWhite.withValues(
                    alpha: 0.6,
                  ),
                  disabledBackgroundColor: AppColors.danger.withValues(
                    alpha: 0.45,
                  ),
                  side: BorderSide(color: AppColors.danger),
                  shape: RoundedRectangleBorder(
                    borderRadius: AppBorderRadius.circular,
                  ),
                ),
                icon: const Icon(Icons.clear_all_rounded, size: 18),
                label: Text(
                  'LIMPIAR',
                  style: TextStyle(
                    fontSize: AppFontSizes.caption * fontScale,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: SizedBox(
              height: 42,
              child: ElevatedButton.icon(
                onPressed: enabled ? onFillAll : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.success,
                  foregroundColor: AppColors.textWhite,
                  disabledBackgroundColor: AppColors.success.withValues(
                    alpha: 0.45,
                  ),
                  disabledForegroundColor: AppColors.textWhite.withValues(
                    alpha: 0.6,
                  ),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: AppBorderRadius.circular,
                  ),
                ),
                icon: const Icon(Icons.done_all_rounded, size: 18),
                label: Text(
                  'RELLENAR',
                  style: TextStyle(
                    fontSize: AppFontSizes.caption * fontScale,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
