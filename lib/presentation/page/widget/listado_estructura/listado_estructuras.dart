import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/core/build_context_extension.dart';
import 'package:skala/core/di/app_composition.dart';
import 'package:skala/domian/entities/nivel_progreso_instalacion.dart';
import 'package:skala/presentation/controller/listado_estructura_controller.dart';
import 'package:skala/presentation/page/widget/listado_estructura/estructura_filtro_avance_page.dart';
import 'package:skala/presentation/page/widget/listado_estructura/estructura_filtro_por_boton_avance_page.dart';
import 'package:skala/presentation/page/widget/listado_estructura/estructura_listados_page.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/theme/busqueda_input_decoration.dart';
import 'package:skala/presentation/utils/nivel_progreso_instalacion_ui.dart';
import 'package:skala/presentation/utils/porcentaje_format_utils.dart';
import 'package:skala/presentation/widgets/remision_header.dart';

// Fix: padding bajo la tarjeta de búsqueda; mismo patrón que lista_remision_page.
const _listadoEstructurasTopPadding = 120.0;

// Refactor: scope en el mismo archivo; la ruta crea/dispose el controller, la page solo lo consume.
class ListadoEstructurasScope extends StatefulWidget {
  const ListadoEstructurasScope({super.key});

  @override
  State<ListadoEstructurasScope> createState() =>
      _ListadoEstructurasScopeState();
}

class _ListadoEstructurasScopeState extends State<ListadoEstructurasScope> {
  late final ListadoEstructurasController _controller =
      createListadoEstructurasController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListadoEstructuras(controller: _controller);
  }
}

class ListadoEstructuras extends StatefulWidget {
  const ListadoEstructuras({super.key, required this.controller});
  final ListadoEstructurasController controller;

  @override
  State<ListadoEstructuras> createState() => _ListadoEstructurasState();
}

class _ListadoEstructurasState extends State<ListadoEstructuras> {
  ListadoEstructurasController get _controller => widget.controller;

  @override
  void initState() {
    super.initState();
    _controller.cargarEstructuras();
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final headerTotal = topInset + remisionHeaderHeight;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.remisionBodyBackground,

        body: Stack(
          clipBehavior: Clip.none,
          children: [
            Column(
              children: [
                RemisionHeader(
                  height: headerTotal,
                  onBack: () => context.pop(),
                  title: 'LISTADO DE\nESTRUCTURAS',
                  compactTypography: true,
                ),
                Expanded(
                  child: EstructuraListadosPage(
                    controller: _controller,
                    topPadding: _listadoEstructurasTopPadding,
                  ),
                ),
              ],
            ),
            Positioned(
              top: headerTotal - remisionSearchCardOverlap,
              left: 10,
              right: 10,
              child: _EstructurasSearchCard(controller: _controller),
            ),
          ],
        ),
      ),
    );
  }
}

// Fix: tarjeta de búsqueda alineada con lista_remision_page (título + campo + chips).
class _EstructurasSearchCard extends StatelessWidget {
  const _EstructurasSearchCard({required this.controller});

  final ListadoEstructurasController controller;

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 6,
      shadowColor: AppColors.primary.withValues(alpha: 0.15),
      borderRadius: AppBorderRadius.circular,
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 12, 10, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            ListenableBuilder(
              listenable: controller,
              builder: (context, _) {
                final queryTrim = controller.buscarController.text.trim();
                return Padding(
                  padding: const EdgeInsets.only(
                    left: 10,
                    right: 10,
                    bottom: 8,
                  ),
                  child: TextField(
                    controller: controller.buscarController,
                    decoration: busquedaInputDecoration(
                      context,
                      hintText: 'Buscar estructura...',
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        color: AppColors.textGrey,
                        size: 22,
                      ),
                      suffixIcon: queryTrim.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                controller.clearSearch();
                                FocusManager.instance.primaryFocus?.unfocus();
                              },
                              icon: const Icon(Icons.close_rounded),
                            )
                          : null,
                    ),
                  ),
                );
              },
            ),
            ListenableBuilder(
              listenable: controller,
              builder: (context, _) => FiltroAvanceBoton(
                avanceSeleccionado: controller.filtroAvance,
                onAvanceSeleccionado: controller.setFiltroAvance,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Refactor: chips de avance con el mismo patrón visual que Filtroboton en remisiones.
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

  // Fix: en vertical un Row fijo no desplaza los chips en pantallas estrechas;
  // ListView horizontal como Filtroboton en lista_remision_page.
  Widget _buildPortraitFilters(BuildContext context) {
    final scale = context.scale;
    // Fix: la altura del contenedor debe coincidir con la del chip (50*scale)
    // para evitar recorte y permitir scroll horizontal fluido.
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
