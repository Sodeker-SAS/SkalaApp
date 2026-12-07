import 'package:material_ui/material_ui.dart';
import 'package:skala/presentation/utils/build_context_extension.dart';
import 'package:skala/domain/entities/listado_estructuras.dart';
import 'package:skala/presentation/page/widget/instalar/instalar_estructura_especificacion_columna_page.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';

// Fix: panel siempre visible como diseño original (img 2); valores API o "—".
class InstalarEstructuraEspecificacionesPanel extends StatelessWidget {
  const InstalarEstructuraEspecificacionesPanel({
    super.key,
    required this.estructura,
  });

  final ListadoEstructuras estructura;

  static String _medidaText(double? value) =>
      value == null ? '—' : value.toStringAsFixed(2);

  static String _specText(String? value) =>
      (value == null || value.trim().isEmpty) ? '—' : value.toUpperCase();

  @override
  Widget build(BuildContext context) {
    final fontScale = context.fontScale;
    final dividerColor = AppColors.primary.withValues(alpha: 0.08);
    final alto = estructura.alto;
    final ancho = estructura.ancho;
    final vidrio = estructura.vidrio;
    final color = estructura.color;
    final structureReference = estructura.structureReference;
    final quantity = estructura.quantity;

    return Padding(
      padding: EdgeInsets.zero,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: AppBorderRadius.circular,
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.07),
              blurRadius: 22,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: AppBorderRadius.circular,
          child: Column(
            children: [
              // Fix: referencia de la estructura de primera en el panel.
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 12,
                ),
                child: _SpecRow(
                  icon: Icons.tag,
                  label: 'Referencia',
                  value: _specText(structureReference),
                  fontScale: fontScale,
                ),
              ),
              Divider(height: 1, thickness: 1, color: dividerColor),
              ColoredBox(
                color: AppColors.background,
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: InstalarEstructuraEspecificacionColumnaPage(
                          icon: Icons.height_rounded,
                          label: 'Alto',
                          value: _medidaText(alto),
                          unit: alto == null ? null : 'm',
                        ),
                      ),
                      _EstructuraPanelDivider(color: dividerColor),
                      Expanded(
                        child: InstalarEstructuraEspecificacionColumnaPage(
                          icon: Icons.swap_horiz_rounded,
                          label: 'Ancho',
                          value: _medidaText(ancho),
                          unit: ancho == null ? null : 'm',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Divider(height: 1, thickness: 1, color: dividerColor),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 12,
                ),
                child: Column(
                  children: [
                    _SpecRow(
                      icon: Icons.window,
                      label: 'Vidrio',
                      value: _specText(vidrio),
                      fontScale: fontScale,
                    ),
                    Divider(height: 10, thickness: 1, color: dividerColor),
                    _SpecRow(
                      icon: Icons.palette_outlined,
                      label: 'Color y acabado',
                      value: _specText(color),
                      fontScale: fontScale,
                    ),
                    Divider(height: 10, thickness: 1, color: dividerColor),
                    _SpecRow(
                      icon: Icons.inventory_2_outlined,
                      label: 'Cantidad',
                      value: quantity == null ? '—' : '$quantity',
                      fontScale: fontScale,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SpecRow extends StatelessWidget {
  const _SpecRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.fontScale,
  });

  final IconData icon;
  final String label;
  final String value;
  final double fontScale;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.primary.withValues(alpha: 0.14),
                AppColors.secondary.withValues(alpha: 0.1),
              ],
            ),
            borderRadius: AppBorderRadius.circular,
          ),
          child: Icon(icon, size: 25, color: AppColors.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12 * fontScale,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textGrey,
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                value,
                style: TextStyle(
                  fontSize: 14 * fontScale,
                  fontWeight: FontWeight.bold,
                  height: 1.35,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _EstructuraPanelDivider extends StatelessWidget {
  const _EstructuraPanelDivider({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: VerticalDivider(width: 1, thickness: 1, color: color),
    );
  }
}
