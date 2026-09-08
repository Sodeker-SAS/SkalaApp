import 'package:flutter/material.dart';
import 'package:skala/core/build_context_extension.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';

class DetallesBotonesRecibidoMasivoPage extends StatelessWidget {
  const DetallesBotonesRecibidoMasivoPage({
    super.key,
    required this.onFillAll,
    required this.onClearAll,
  });

  final VoidCallback onFillAll;
  final VoidCallback onClearAll;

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
                onPressed: onClearAll,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textWhite,
                  backgroundColor: AppColors.danger,
                  side: BorderSide(color: AppColors.danger),
                  shape: RoundedRectangleBorder(
                    borderRadius: AppBorderRadius.circular,
                  ),
                ),
                icon: const Icon(Icons.clear_all_rounded, size: 18),
                label: Text(
                  'LIMPIAR',
                  style: TextStyle(
                    fontSize: 12 * fontScale,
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
                onPressed: onFillAll,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.success,
                  foregroundColor: AppColors.textWhite,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: AppBorderRadius.circular,
                  ),
                ),
                icon: const Icon(Icons.done_all_rounded, size: 18),
                label: Text(
                  'RELLENAR',
                  style: TextStyle(
                    fontSize: 12 * fontScale,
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
