import 'package:material_ui/material_ui.dart';
import 'package:skala/presentation/page/widget/instalacion_referencia/instalacion_referencia_colores.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/utils/build_context_extension.dart';

/// Filtro rápido por estado (conteo + etiqueta) de la pestaña Instalar.
/// Inactivo: borde blanco; activo: fondo claro y borde primario (mockup).
class FiltroEstadoCard extends StatelessWidget {
  const FiltroEstadoCard({
    super.key,
    required this.count,
    required this.label,
    required this.color,
    required this.active,
    required this.onTap,
  });

  final int count;
  final String label;
  final Color color;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final f = context.fontScale;
    return Semantics(
      button: true,
      selected: active,
      child: Material(
        color: active ? InstalacionReferenciaColores.selectedBg : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: active ? AppColors.primary : Colors.white,
            width: 2,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 22 * f,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12 * f,
                    color: InstalacionReferenciaColores.body,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
