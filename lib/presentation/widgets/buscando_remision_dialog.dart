import 'package:material_ui/material_ui.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/theme/app_text_style.dart';
import 'package:skala/presentation/widgets/dotted_loading_indicator.dart';

// Fix: al abrir una notificación (lista o push) solo se veía un spinner sin
// texto; ahora el usuario sabe que se está buscando la remisión. No se puede
// cerrar: se cierra solo al terminar la búsqueda.
class BuscandoRemisionDialog extends StatelessWidget {
  const BuscandoRemisionDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Center(
        child: Padding(
          // Fix: tarjeta ancha con bordes redondeados (estilo de referencia).
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Material(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(20),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 28),
                child: SizedBox(
                  width: double.infinity,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const DottedLoadingIndicator(),
                      const SizedBox(height: 20),
                      Text(
                        'Buscando remisión…',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.title(
                          context,
                        ).copyWith(color: AppColors.textBlack),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
