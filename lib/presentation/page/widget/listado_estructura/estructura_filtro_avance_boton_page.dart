import 'package:material_ui/material_ui.dart';
import 'package:skala/presentation/utils/build_context_extension.dart';
import 'package:skala/domain/entities/nivel_progreso_instalacion.dart';
import 'package:skala/presentation/page/widget/listado_estructura/estructura_filtro_avance_page.dart';
import 'package:skala/presentation/page/widget/listado_estructura/estructura_filtro_por_boton_avance_page.dart';
import 'package:skala/presentation/utils/nivel_progreso_instalacion_ui.dart';
import 'package:skala/presentation/utils/porcentaje_format_utils.dart';

// Fix: chips TODOS/Bajo/Medio/Completo para Instalar; archivo propio (≤300 líneas).
class FiltroAvanceBoton extends StatefulWidget {
  const FiltroAvanceBoton({
    super.key,
    required this.avanceSeleccionado,
    required this.onAvanceSeleccionado,
  });

  final NivelProgresoInstalacion? avanceSeleccionado;
  final ValueChanged<NivelProgresoInstalacion?> onAvanceSeleccionado;

  @override
  State<FiltroAvanceBoton> createState() => _FiltroAvanceBotonState();
}

class _FiltroAvanceBotonState extends State<FiltroAvanceBoton> {
  static const _filtroAvances = [
    NivelProgresoInstalacion.todos,
    NivelProgresoInstalacion.bajo,
    NivelProgresoInstalacion.medio,
    NivelProgresoInstalacion.completo,
  ];

  bool _estaSeleccionado(NivelProgresoInstalacion nivel) {
    if (nivel == NivelProgresoInstalacion.todos) {
      return widget.avanceSeleccionado == null ||
          widget.avanceSeleccionado == NivelProgresoInstalacion.todos;
    }
    return widget.avanceSeleccionado == nivel;
  }

  void _onTapAvance(NivelProgresoInstalacion nivel) {
    // Fix: TODOS limpia el filtro; PorcentajeInstalacionReglas.nivel nunca devuelve todos.
    if (nivel == NivelProgresoInstalacion.todos) {
      widget.onAvanceSeleccionado(null);
      return;
    }
    final seleccionado = widget.avanceSeleccionado == nivel;
    widget.onAvanceSeleccionado(seleccionado ? null : nivel);
  }

  Widget _buildPortraitFilters(BuildContext context) {
    final scale = context.scale;
    final buttonHeight = 35 * scale;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SizedBox(
        height: buttonHeight,
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
          scrollDirection: Axis.horizontal,
          itemCount: _filtroAvances.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            final nivel = _filtroAvances[index];
            return EstructuraFiltroPorBotonAvancePage(
              text: nivelProgresoInstalacionLabel(nivel),
              color: colorNivelProgresoInstalacion(nivel),
              seleccionado: _estaSeleccionado(nivel),
              ontap: () => _onTapAvance(nivel),
            );
          },
        ),
      ),
    );
  }

  Widget _buildLandscapeFilters(BuildContext context) {
    final buttonHeight = 40.0 * context.fontScale;
    final buttonFontSize = 12.0 * context.fontScale;

    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 6),
      child: SizedBox(
        height: buttonHeight,
        child: Row(
          children: [
            for (var i = 0; i < _filtroAvances.length; i++) ...[
              if (i > 0) const SizedBox(width: 6),
              Expanded(
                child: EstructuraFiltroAvancePage(
                  text: nivelProgresoInstalacionLabel(_filtroAvances[i]),
                  color: colorNivelProgresoInstalacion(_filtroAvances[i]),
                  seleccionado: _estaSeleccionado(_filtroAvances[i]),
                  height: buttonHeight,
                  fontSize: buttonFontSize,
                  ontap: () => _onTapAvance(_filtroAvances[i]),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLandscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;

    return isLandscape
        ? _buildLandscapeFilters(context)
        : _buildPortraitFilters(context);
  }
}
