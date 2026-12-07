import 'package:material_ui/material_ui.dart';
import 'package:skala/presentation/utils/build_context_extension.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';

// Fix: modal (no diálogo centrado) con las dos acciones tras un escaneo exitoso.
class OpcionesEscaneoSheet extends StatelessWidget {
  const OpcionesEscaneoSheet({
    super.key,
    required this.onRecibir,
    required this.onInstalar,
  });

  final VoidCallback onRecibir;
  final VoidCallback onInstalar;

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(24, 20, 24, bottomPadding + 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.textGrey,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            '¿Qué deseas hacer?',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18 * context.fontScale,
              fontWeight: FontWeight.bold,
              color: AppColors.textBlack,
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.textWhite,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: AppBorderRadius.circular,
              ),
            ),
            onPressed: onRecibir,
            child: const Text('Recibir'),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: AppBorderRadius.circular,
              ),
            ),
            onPressed: onInstalar,
            child: const Text('Instalar'),
          ),
        ],
      ),
    );
  }
}
