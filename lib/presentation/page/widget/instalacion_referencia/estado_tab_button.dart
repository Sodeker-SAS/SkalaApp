import 'package:material_ui/material_ui.dart';
import 'package:skala/presentation/page/widget/instalacion_referencia/instalacion_referencia_colores.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/utils/build_context_extension.dart';

/// «1 unidad» / «N unidades».
String unidades(int n) => n == 1 ? '1 unidad' : '$n unidades';

/// Pestaña de estado con su conteo; el texto se reduce si no cabe.
class EstadoTabButton extends StatelessWidget {
  const EstadoTabButton({
    super.key,
    required this.label,
    required this.count,
    required this.active,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: active,
      child: Material(
        color: active ? AppColors.primary : Colors.white,
        shape: StadiumBorder(
          side: BorderSide(
            color: active ? AppColors.primary : const Color(0xFFCFD3DD),
          ),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: SizedBox(
            height: 44,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '$label ($count)',
                    style: TextStyle(
                      fontSize: 13 * context.fontScale,
                      fontWeight: FontWeight.w500,
                      color: active
                          ? Colors.white
                          : InstalacionReferenciaColores.body,
                    ),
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
