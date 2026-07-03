import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/core/build_context_extension.dart';
import 'package:skala/core/di/app_composition.dart';
import 'package:skala/domian/entities/listado_estructuras.dart' as entity;
import 'package:skala/domian/entities/nivel_progreso_instalacion.dart';
import 'package:skala/presentation/controller/listado_estructura_controller.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/theme/busqueda_input_decoration.dart';
import 'package:skala/presentation/utils/porcentaje_format_utils.dart';
import 'package:skala/presentation/widgets/remision_header.dart';

// Fix: padding bajo la tarjeta de búsqueda; mismo patrón que lista_remision_page.
const _listadoEstructurasTopPadding = 100.0;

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
  final TextEditingController _buscarController = TextEditingController();
  NivelProgresoInstalacion? _filtroAvance;

  @override
  void initState() {
    super.initState();
    _controller.cargarEstructuras();
    _buscarController.addListener(_onBusquedaCambiada);
  }

  @override
  void dispose() {
    _buscarController
      ..removeListener(_onBusquedaCambiada)
      ..dispose();
    super.dispose();
  }

  void _onBusquedaCambiada() => setState(() {});

  List<entity.ListadoEstructuras> _estructurasFiltradas(
    List<entity.ListadoEstructuras> estructuras,
  ) {
    final query = _buscarController.text.trim().toLowerCase();
    return estructuras.where((item) {
      final coincideBusqueda =
          query.isEmpty ||
          item.referencia.toLowerCase().contains(query) ||
          item.ubicacion.toLowerCase().contains(query) ||
          item.vidrio.toLowerCase().contains(query) ||
          item.color.toLowerCase().contains(query);

      final coincideFiltro =
          _filtroAvance == null ||
          nivelPorcentajeInstalacion(item.porcentajeInstalacion) ==
              _filtroAvance;

      return coincideBusqueda && coincideFiltro;
    }).toList();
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
                  child: _ListadoEstructuras(
                    controller: widget.controller,
                    topPadding: _listadoEstructurasTopPadding,
                    estructurasFiltradas: _estructurasFiltradas,
                  ),
                ),
              ],
            ),
            Positioned(
              top: headerTotal - remisionSearchCardOverlap,
              left: 10,
              right: 10,
              child: _EstructurasSearchCard(
                controller: _buscarController,
                filtroAvance: _filtroAvance,
                onFiltroAvance: (nivel) =>
                    setState(() => _filtroAvance = nivel),
                onLimpiarBusqueda: () {
                  _buscarController.clear();
                  FocusManager.instance.primaryFocus?.unfocus();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Fix: tarjeta de búsqueda alineada con lista_remision_page (título + campo + chips).
class _EstructurasSearchCard extends StatelessWidget {
  const _EstructurasSearchCard({
    required this.controller,
    required this.filtroAvance,
    required this.onFiltroAvance,
    required this.onLimpiarBusqueda,
  });

  final TextEditingController controller;
  final NivelProgresoInstalacion? filtroAvance;
  final ValueChanged<NivelProgresoInstalacion?> onFiltroAvance;
  final VoidCallback onLimpiarBusqueda;

  @override
  Widget build(BuildContext context) {
    final queryTrim = controller.text.trim();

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
            Padding(
              padding: const EdgeInsets.only(left: 10, right: 10, bottom: 8),
              child: TextField(
                controller: controller,
                decoration: busquedaInputDecoration(
                  context,
                  hintText: 'Buscar estructura...',
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: AppColors.text2,
                    size: 22,
                  ),
                  suffixIcon: queryTrim.isNotEmpty
                      ? IconButton(
                          onPressed: onLimpiarBusqueda,
                          icon: const Icon(Icons.close_rounded),
                        )
                      : null,
                ),
              ),
            ),
            FiltroAvanceBoton(
              avanceSeleccionado: filtroAvance,
              onAvanceSeleccionado: onFiltroAvance,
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
    NivelProgresoInstalacion.bajo,
    NivelProgresoInstalacion.medio,
    NivelProgresoInstalacion.completo,
  ];

  void _onTapAvance(NivelProgresoInstalacion nivel) {
    final seleccionado = widget.avanceSeleccionado == nivel;
    widget.onAvanceSeleccionado(seleccionado ? null : nivel);
  }

  Color _colorAvance(NivelProgresoInstalacion nivel) => switch (nivel) {
    NivelProgresoInstalacion.bajo => AppColors.danger,
    NivelProgresoInstalacion.medio => AppColors.warning,
    NivelProgresoInstalacion.completo => AppColors.success,
  };

  String _labelAvance(NivelProgresoInstalacion nivel) => switch (nivel) {
    NivelProgresoInstalacion.bajo => 'Bajo',
    NivelProgresoInstalacion.medio => 'Medio',
    NivelProgresoInstalacion.completo => 'Completo',
  };

  Widget _buildPortraitFilters(BuildContext context) {
    final scale = context.scale;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SizedBox(
        height: 35 * scale,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < _filtroAvances.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              _FiltroporBotonAvance(
                text: _labelAvance(_filtroAvances[i]),
                color: _colorAvance(_filtroAvances[i]),
                seleccionado: widget.avanceSeleccionado == _filtroAvances[i],
                ontap: () => _onTapAvance(_filtroAvances[i]),
              ),
            ],
          ],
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
                child: _FiltroporBotonAvanceLandscape(
                  text: _labelAvance(_filtroAvances[i]),
                  color: _colorAvance(_filtroAvances[i]),
                  seleccionado: widget.avanceSeleccionado == _filtroAvances[i],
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

class _FiltroporBotonAvance extends StatelessWidget {
  const _FiltroporBotonAvance({
    required this.text,
    required this.color,
    required this.seleccionado,
    required this.ontap,
  });

  final String text;
  final Color color;
  final bool seleccionado;
  final VoidCallback ontap;

  @override
  Widget build(BuildContext context) {
    final scale = context.scale;
    final fontScale = context.fontScale;
    return InkWell(
      onTap: ontap,
      borderRadius: AppBorderRadius.circular,
      splashColor: color.withValues(alpha: 0.2),
      child: Container(
        width: 100 * scale,
        height: 50 * scale,
        decoration: BoxDecoration(
          color: seleccionado
              ? color.withValues(alpha: 0.12)
              : const Color.fromARGB(255, 250, 250, 250),
          borderRadius: AppBorderRadius.circular,
          border: Border.all(
            color: seleccionado ? color : Colors.black.withValues(alpha: 0.1),
            width: seleccionado ? 1.5 : 1,
          ),
        ),
        child: Center(
          child: Text(
            text,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: seleccionado ? color : Colors.black,
              fontSize: 12 * fontScale,
            ),
          ),
        ),
      ),
    );
  }
}

class _FiltroporBotonAvanceLandscape extends StatelessWidget {
  const _FiltroporBotonAvanceLandscape({
    required this.text,
    required this.color,
    required this.seleccionado,
    required this.height,
    required this.fontSize,
    required this.ontap,
  });

  final String text;
  final Color color;
  final bool seleccionado;
  final double height;
  final double fontSize;
  final VoidCallback ontap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: ontap,
      borderRadius: AppBorderRadius.circular,
      splashColor: color.withValues(alpha: 0.2),
      child: Container(
        width: double.infinity,
        height: height,
        decoration: BoxDecoration(
          color: seleccionado
              ? color.withValues(alpha: 0.12)
              : const Color.fromARGB(255, 250, 250, 250),
          borderRadius: AppBorderRadius.circular,
          border: Border.all(
            color: seleccionado ? color : Colors.black.withValues(alpha: 0.1),
            width: seleccionado ? 1.5 : 1,
          ),
        ),
        child: Center(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: seleccionado ? color : Colors.black,
              fontSize: fontSize,
            ),
          ),
        ),
      ),
    );
  }
}

class _ListadoEstructuras extends StatelessWidget {
  const _ListadoEstructuras({
    required this.controller,
    required this.topPadding,
    required this.estructurasFiltradas,
  });

  final ListadoEstructurasController controller;
  final double topPadding;
  final List<entity.ListadoEstructuras> Function(
    List<entity.ListadoEstructuras>,
  )
  estructurasFiltradas;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final estructuras = controller.estructuras;
        if (estructuras == null) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.errorMessage != null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                controller.errorMessage!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14 * context.fontScale,
                  color: AppColors.text2,
                ),
              ),
            ),
          );
        }

        final filtradas = estructurasFiltradas(estructuras);
        final hayFiltroActivo = filtradas.length != estructuras.length;

        return Stack(
          children: [
            Opacity(
              opacity: controller.busy ? 0.5 : 1,
              child: CustomScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                slivers: [
                  SliverPadding(padding: EdgeInsets.only(top: topPadding)),
                  if (filtradas.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Text(
                          hayFiltroActivo
                              ? 'No hay resultados'
                              : 'No hay estructuras',
                          style: TextStyle(
                            fontSize: 14 * context.fontScale,
                            color: AppColors.text2,
                          ),
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(
                        10,
                        0,
                        10,
                        88 + MediaQuery.paddingOf(context).bottom,
                      ),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate((context, index) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _ListadoEstructurasItem(
                              estructura: filtradas[index],
                              onTap: () {
                                context.push(
                                  '/instalar',
                                  extra: filtradas[index],
                                );
                              },
                            ),
                          );
                        }, childCount: filtradas.length),
                      ),
                    ),
                ],
              ),
            ),
            if (controller.busy)
              const Align(
                alignment: Alignment.topCenter,
                child: LinearProgressIndicator(minHeight: 2),
              ),
          ],
        );
      },
    );
  }
}

class _ListadoEstructurasItem extends StatelessWidget {
  const _ListadoEstructurasItem({
    required this.estructura,
    required this.onTap,
  });
  final entity.ListadoEstructuras estructura;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // Fix: colorBadgePorcentaje evita colisión con el widget ListadoEstructuras del mismo archivo.
    final color = colorBadgePorcentaje(estructura.porcentajeInstalacion);
    final fontScale = context.fontScale;
    final medidas = '${estructura.alto} x ${estructura.ancho} m';

    return Material(
      elevation: 2,
      shadowColor: Colors.black.withValues(alpha: 0.08),
      borderRadius: AppBorderRadius.circular,
      clipBehavior: Clip.antiAlias,
      color: Colors.white,
      child: InkWell(
        onTap: onTap,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                width: 4,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: const BorderRadius.only(
                    topLeft: AppBorderRadius.radius,
                    bottomLeft: AppBorderRadius.radius,
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.grid_view_rounded,
                          color: color,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              estructura.referencia,
                              style: TextStyle(
                                fontSize: 15 * fontScale,
                                fontWeight: FontWeight.w700,
                                color: AppColors.text1,
                              ),
                            ),
                            const SizedBox(height: 6),
                            _EstructurasInfoRow(
                              icon: Icons.location_on_outlined,
                              text: estructura.ubicacion,
                            ),
                            _EstructurasInfoRow(
                              icon: Icons.straighten_rounded,
                              text: medidas,
                            ),
                            _EstructurasInfoRow(
                              icon: Icons.window_outlined,
                              text: estructura.vidrio,
                            ),
                            _EstructurasInfoRow(
                              icon: Icons.palette_outlined,
                              text: estructura.color,
                              maxLines: 2,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      _EstructurasAvanceRing(
                        porcentaje: estructura.porcentajeInstalacion,
                        color: color,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EstructurasInfoRow extends StatelessWidget {
  const _EstructurasInfoRow({
    required this.icon,
    required this.text,
    this.maxLines = 1,
  });

  final IconData icon;
  final String text;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 14, color: AppColors.text2),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              maxLines: maxLines,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12 * context.fontScale,
                color: AppColors.text2,
                height: 1.25,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EstructurasAvanceRing extends StatelessWidget {
  const _EstructurasAvanceRing({required this.porcentaje, required this.color});

  final double porcentaje;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final fontScale = context.fontScale;
    final valor = porcentaje.clamp(0.0, 1.0);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: 62,
          height: 62,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 62,
                height: 62,
                child: CircularProgressIndicator(
                  value: valor,
                  strokeWidth: 5,
                  backgroundColor: color.withValues(alpha: 0.14),
                  color: color,
                  strokeCap: StrokeCap.round,
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    porcentajeTexto(porcentaje),
                    style: TextStyle(
                      fontSize: 13 * fontScale,
                      fontWeight: FontWeight.w800,
                      color: color,
                      height: 1,
                    ),
                  ),
                  Text(
                    'AVANCE',
                    style: TextStyle(
                      fontSize: 8.5 * fontScale,
                      fontWeight: FontWeight.w600,
                      color: AppColors.text2,
                      letterSpacing: 0.2,
                      height: 1.1,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Icon(Icons.arrow_forward_ios_rounded, size: 25, color: AppColors.text2),
      ],
    );
  }
}
