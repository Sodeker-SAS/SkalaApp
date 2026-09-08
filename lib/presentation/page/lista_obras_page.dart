import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/core/build_context_extension.dart';
import 'package:skala/core/di/app_composition.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domian/entities/estado_obra.dart';
import 'package:skala/domian/entities/obra.dart';
import 'package:skala/presentation/controller/lista_obras_controller.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/busqueda_input_decoration.dart';
import 'package:skala/presentation/utils/fecha_format_utils.dart';
import 'package:skala/presentation/widgets/fecha_qx_picker.dart';
import 'package:skala/presentation/widgets/remision_header.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/utils/estado_color_utils.dart';
import 'package:skala/presentation/utils/estado_obra_iu.dart';

// Fix: padding superior del listado bajo la tarjeta de búsqueda; ajustar solo en esta pantalla.
const _listaObrasTopPadding = 120.0;

// Refactor: scope en el mismo archivo; la ruta crea/dispose el controller, la page solo lo consume.
class ListaObrasScope extends StatefulWidget {
  const ListaObrasScope({super.key});

  @override
  State<ListaObrasScope> createState() => _ListaObrasScopeState();
}

class _ListaObrasScopeState extends State<ListaObrasScope> {
  late final ListaObrasController _controller = createListaObrasController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListaObrasPage(controller: _controller);
  }
}

// Fix: gris de subtítulos alineado con lista_remision_page.
final _subtitleGrey = AppColors.textGrey;

class ListaObrasPage extends StatefulWidget {
  const ListaObrasPage({super.key, required this.controller});

  final ListaObrasController controller;

  @override
  State<ListaObrasPage> createState() => _ListaObrasPageState();
}

class _ListaObrasPageState extends State<ListaObrasPage> {
  ListaObrasController get _controller => widget.controller;
  @override
  void initState() {
    super.initState();
    _controller.cargarObras();
  }

  // Refactor: Fecha Qx vía showFechaQxPicker; la page solo aplica filtro y log.
  Future<void> _abrirCalendario(BuildContext context) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final fecha = await showFechaQxPicker(
      context,
      initialDate: _controller.fechaSeleccionada ?? DateTime.now(),
    );
    if (fecha != null) {
      _controller.setFechaSeleccionada(fecha);
      AppLogger.instance.info('Fecha seleccionada: $fecha');
    }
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
        // Fix: sin fondo gris las tarjetas no contrastan como en lista_remision_page.
        backgroundColor: remisionBodyBackground,
        body: Stack(
          clipBehavior: Clip.none,
          children: [
            Column(
              children: [
                RemisionHeader(
                  height: headerTotal,
                  onBack: () => context.pop(),
                  title: 'Obras',
                ),
                Expanded(
                  child: _ObrasLista(
                    controller: _controller,
                    // Fix: la lista debe empezar bajo la tarjeta de búsqueda flotante, no bajo el status bar.
                    topPadding: _listaObrasTopPadding,
                  ),
                ),
              ],
            ),
            Positioned(
              top: headerTotal - remisionSearchCardOverlap,
              left: 10,
              right: 10,
              child: _RemisionSearchCard(
                controller: _controller,
                onAbrirCalendario: () => _abrirCalendario(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ObrasLista extends StatelessWidget {
  final ListaObrasController controller;
  final double topPadding;

  const _ObrasLista({required this.controller, required this.topPadding});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final obras = controller.obras;
        if (obras == null) {
          // Fix: spinner solo mientras busy; si terminó con error, mostrar mensaje.
          if (controller.busy) {
            return const Center(child: CircularProgressIndicator());
          }
          final error = controller.errorMessage;
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                error ?? 'No se pudieron cargar las obras',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14 * context.fontScale,
                  color: _subtitleGrey,
                ),
              ),
            ),
          );
        }

        final filtradas = controller.obrasFiltradas;
        final queryTrim = controller.buscarcontroller.text.trim();
        final hayFiltroActivo =
            queryTrim.isNotEmpty ||
            controller.fechaSeleccionada != null ||
            controller.estadoSeleccionado != null;

        // Fix: scroll infinito de a 20; al acercarse al final pide otra página al controller.
        return Stack(
          children: [
            Opacity(
              opacity: controller.busy ? 0.5 : 1,
              child: NotificationListener<ScrollNotification>(
                onNotification: (notification) {
                  if (notification.metrics.pixels >=
                      notification.metrics.maxScrollExtent - 240) {
                    controller.loadMore();
                  }
                  return false;
                },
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
                                : 'No hay obras',
                            style: TextStyle(
                              fontSize: 14 * context.fontScale,
                              color: _subtitleGrey,
                            ),
                          ),
                        ),
                      )
                    else ...[
                      SliverList(
                        delegate: SliverChildBuilderDelegate((context, index) {
                          final item = filtradas[index];
                          return Padding(
                            padding: const EdgeInsets.only(
                              bottom: 10,
                              left: 10,
                              right: 10,
                            ),
                            child: _ObrasItem(
                              obra: item,
                              onTap: () {
                                context.push('/submennu_obra', extra: item);
                                FocusManager.instance.primaryFocus?.unfocus();
                              },
                            ),
                          );
                        }, childCount: filtradas.length),
                      ),
                      if (controller.tieneMasObras)
                        const SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            child: Center(
                              child: SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ],
                ),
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

class _ObrasItem extends StatelessWidget {
  final Obra obra;
  final VoidCallback onTap;
  const _ObrasItem({required this.obra, required this.onTap});

  IconData _iconEstadoObra(EstadoObra estado) => switch (estado) {
    EstadoObra.todos => Icons.apps_rounded,
    EstadoObra.creado => Icons.construction,
    EstadoObra.radicado => Icons.construction,
    EstadoObra.finalizado => Icons.check_circle,
    EstadoObra.anulado => Icons.cancel,
  };

  @override
  Widget build(BuildContext context) {
    final fontScale = context.fontScale;
    final estadoObra = EstadoObra.fromString(obra.estado.toString());
    final color = EstadoObraColorUtils.colorEstadosObra(
      estadoObra.code.toString(),
    );
    // Fix: Row+stretch en SliverList recibe altura infinita; IntrinsicHeight acota la franja izquierda.
    return Material(
      shadowColor: Colors.black.withValues(alpha: 0.08),
      elevation: 2,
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
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 14,
                  ),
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
                          _iconEstadoObra(estadoObra),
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
                              obra.nombreobra,
                              style: TextStyle(
                                fontSize: 15 * fontScale,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textBlack,
                              ),
                            ),
                            Text(
                              obra.direccion,
                              style: TextStyle(
                                fontSize: 12 * fontScale,
                                color: AppColors.textGrey,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(
                                  Icons.calendar_today_outlined,
                                  size: 14,
                                  color: AppColors.textGrey,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  formatearFechaSinHora(obra.fechaCreacion),
                                  style: TextStyle(
                                    fontSize: 12 * fontScale,
                                    color: AppColors.textGrey,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 120,
                        height: 30,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.1),
                          borderRadius: AppBorderRadius.circular,
                        ),
                        child: Text(
                          estadoObraLabel(estadoObra),
                          style: TextStyle(
                            fontSize: 11 * fontScale,
                            fontWeight: FontWeight.w600,
                            color: color,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(Icons.chevron_right_rounded, size: 30, color: color),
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

class _RemisionSearchCard extends StatelessWidget {
  const _RemisionSearchCard({
    required this.controller,
    required this.onAbrirCalendario,
  });

  final ListaObrasController controller;
  final Future<void> Function() onAbrirCalendario;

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
          mainAxisSize: MainAxisSize.min,
          children: [
            ListenableBuilder(
              listenable: controller,
              builder: (context, _) {
                final queryTrim = controller.buscarcontroller.text.trim();
                final fechaseleccionadaobra = controller.fechaSeleccionada;

                if (fechaseleccionadaobra != null) {
                  return Padding(
                    padding: const EdgeInsets.only(
                      left: 10,
                      right: 10,
                      bottom: 8,
                    ),
                    child: TextField(
                      controller: controller.fechaController,
                      readOnly: true,
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                        fontSize: 14 * context.fontScale,
                      ),
                      decoration: busquedaInputDecoration(
                        context,
                        hintText: 'Seleccionar fecha',
                        prefixIcon: Icon(
                          Icons.event_rounded,
                          color: AppColors.primary,
                          size: 20,
                        ),
                        suffixIcon: IconButton(
                          onPressed: controller.clearFechaSeleccionada,
                          icon: Icon(
                            Icons.close_rounded,
                            color: AppColors.textGrey,
                          ),
                        ),
                      ),
                    ),
                  );
                }

                return Padding(
                  padding: const EdgeInsets.only(
                    left: 10,
                    right: 10,
                    bottom: 8,
                  ),
                  child: TextField(
                    controller: controller.buscarcontroller,
                    decoration: busquedaInputDecoration(
                      context,
                      hintText: 'Buscar obra',
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        color: AppColors.textGrey,
                        size: 22,
                      ),
                      suffixIcon: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (queryTrim.isNotEmpty)
                            IconButton(
                              onPressed: () {
                                controller.clearSearch();
                                FocusManager.instance.primaryFocus?.unfocus();
                              },
                              icon: const Icon(Icons.close_rounded),
                            ),
                          IconButton(
                            onPressed: onAbrirCalendario,
                            icon: Icon(
                              Icons.calendar_month_rounded,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
            ListenableBuilder(
              listenable: controller,
              builder: (context, _) => Filtroboton(
                estadoseleccionado: controller.estadoSeleccionado,
                onEstadosSeleccionados: controller.setEstadosSeleccionados,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class Filtroboton extends StatefulWidget {
  const Filtroboton({
    super.key,
    required this.estadoseleccionado,
    required this.onEstadosSeleccionados,
  });

  final EstadoObra? estadoseleccionado;
  final ValueChanged<EstadoObra?> onEstadosSeleccionados;

  @override
  State<Filtroboton> createState() => _FiltrobotonState();
}

class _FiltrobotonState extends State<Filtroboton> {
  // Fix: incluye TODAS como primer chip; sin filtro activo equivale a todos.
  static const _filtroEstados = [
    EstadoObra.todos,
    EstadoObra.creado,
    EstadoObra.radicado,
    EstadoObra.finalizado,
    EstadoObra.anulado,
  ];

  bool _estaSeleccionado(EstadoObra estado) {
    if (estado == EstadoObra.todos) {
      return widget.estadoseleccionado == null;
    }
    return widget.estadoseleccionado == estado;
  }

  void _onTapEstado(EstadoObra estado) {
    // Fix: TODAS limpia el filtro; no usar código 0 en el controller.
    if (estado == EstadoObra.todos) {
      widget.onEstadosSeleccionados(null);
      return;
    }
    final seleccionado = widget.estadoseleccionado == estado;
    widget.onEstadosSeleccionados(seleccionado ? null : estado);
  }

  // Fix: con 3 chips, scroll horizontal evita overflow en pantallas estrechas.
  Widget _buildPortraitFilters(BuildContext context) {
    final scale = context.scale;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SizedBox(
        height: 35 * scale,
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          scrollDirection: Axis.horizontal,
          itemCount: _filtroEstados.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            final estado = _filtroEstados[index];
            return _FiltroporBoton(
              text: estadoObraLabel(estado),
              color: EstadoObraColorUtils.colorEstadosObra(
                estado.code.toString(),
              ),
              seleccionado: _estaSeleccionado(estado),
              textseleccionado: false,
              ontap: () => _onTapEstado(estado),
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
            for (var i = 0; i < _filtroEstados.length; i++) ...[
              if (i > 0) const SizedBox(width: 6),
              Expanded(
                child: _FiltroporBotonLandscape(
                  text: estadoObraLabel(_filtroEstados[i]),
                  color: EstadoObraColorUtils.colorEstadosObra(
                    _filtroEstados[i].code.toString(),
                  ),
                  seleccionado: _estaSeleccionado(_filtroEstados[i]),
                  height: buttonHeight,
                  fontSize: buttonFontSize,
                  ontap: () => _onTapEstado(_filtroEstados[i]),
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

class _FiltroporBoton extends StatelessWidget {
  final String text;
  final Color color;
  final bool seleccionado;
  final bool textseleccionado;
  final VoidCallback ontap;

  const _FiltroporBoton({
    required this.text,
    required this.color,
    required this.seleccionado,
    required this.textseleccionado,
    required this.ontap,
  });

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
              : Color.fromARGB(255, 250, 250, 250),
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
              color: seleccionado
                  ? (textseleccionado ? Colors.black : color)
                  : Colors.black,
              fontSize: 12 * fontScale,
            ),
          ),
        ),
      ),
    );
  }
}

class _FiltroporBotonLandscape extends StatelessWidget {
  final String text;
  final Color color;
  final bool seleccionado;
  final double height;
  final double fontSize;
  final VoidCallback ontap;

  const _FiltroporBotonLandscape({
    required this.text,
    required this.color,
    required this.seleccionado,
    required this.height,
    required this.fontSize,
    required this.ontap,
  });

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
              : Color.fromARGB(255, 250, 250, 250),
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
