import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/core/build_context_extension.dart';
import 'package:skala/core/di/app_composition.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domian/entities/estado_remision.dart';
import 'package:skala/domian/entities/obra.dart';
import 'package:skala/domian/entities/remision.dart';
import 'package:skala/presentation/controller/lista_remision_controller.dart';
import 'package:skala/presentation/page/detalles_remision_page.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/theme/busqueda_input_decoration.dart';
import 'package:skala/presentation/utils/estado_color_utils.dart';
import 'package:skala/presentation/utils/estado_remision_ui.dart';
import 'package:skala/presentation/utils/fecha_format_utils.dart';
import 'package:skala/presentation/widgets/fecha_qx_picker.dart';
import 'package:skala/presentation/widgets/remision_header.dart';

// Fix: padding superior del listado bajo la tarjeta de búsqueda; la tarjeta de remisiones es más alta (título + filtros).
const _listaRemisionTopPadding = 155.0;

// Fix: al volver de info_estructura GoRouter recreaba el controller en el builder
// y remisiones quedaba null sin recargar; el scope conserva el controller en State.
class ListadoRemisionScope extends StatefulWidget {
  const ListadoRemisionScope({super.key, required this.obra});

  final Obra obra;
  @override
  State<ListadoRemisionScope> createState() => _ListadoRemisionScopeState();
}

class _ListadoRemisionScopeState extends State<ListadoRemisionScope> {
  late final ListadoRemisionController _controller =
      createListadoRemisionController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListadoRemisionPage(
      controller: _controller,
      obra: widget.obra,
    );
  }
}

class ListadoRemisionPage extends StatefulWidget {
  const ListadoRemisionPage({
    super.key,
    required this.controller,
    required this.obra,
  });

  final ListadoRemisionController controller;
  // Fix: Obra completa para header y DetalleRemisionRouteArgs (General exige Obra).
  final Obra obra;
  @override
  State<ListadoRemisionPage> createState() => _ListadoRemisionPageState();
}

class _ListadoRemisionPageState extends State<ListadoRemisionPage> {
  ListadoRemisionController get _controller => widget.controller;
  final _subtitleGrey = AppColors.text2;
  @override
  void initState() {
    super.initState();
    _controller.cargarRemisiones(consecutivoObra: widget.obra.referencia);
  }

  // Fix: el icono de calendario no filtraba; mismo flujo que lista_obras_page.
  Future<void> _abrirCalendario(BuildContext context) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final fecha = await showFechaQxPicker(
      context,
      initialDate: _controller.fechaseleccionadaremision ?? DateTime.now(),
    );
    if (fecha != null) {
      _controller.setFechaSeleccionada(fecha);
      AppLogger.instance.info(
        'Fecha remisión seleccionada: $fecha',
        tag: 'Remisiones',
      );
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
        backgroundColor: remisionBodyBackground,
        // Fix: Stack + Positioned evita que AppBar tape la búsqueda (Transform.translate).
        body: Stack(
          clipBehavior: Clip.none,
          children: [
            Column(
              children: [
                RemisionHeader(
                  height: headerTotal,
                  onBack: () => context.pop(),
                  title: widget.obra.nombreobra,
                  subtitle: widget.obra.direccion,
                  showLocationIcon: true,
                ),
                Expanded(
                  child: _RemisionLista(
                    controller: _controller,
                    obra: widget.obra,
                    subtitleGrey: _subtitleGrey,
                    onAbrirCalendario: () => _abrirCalendario(context),
                    topPadding: _listaRemisionTopPadding,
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
        floatingActionButton: SizedBox(
          width: 70,
          height: 70,
          child: IconButton(
            style: IconButton.styleFrom(
              backgroundColor: AppColors.secondary,
              shape: CircleBorder(),
            ),
            onPressed: () async {
              context.push('/scaner');
            },
            icon: Icon(Icons.qr_code_scanner, size: 30, color: AppColors.text3),
          ),
        ),
      ),
    );
  }
}

// Fix: tarjeta única encima del borde header/body; va después en el Stack para no quedar tapada.
class _RemisionSearchCard extends StatelessWidget {
  const _RemisionSearchCard({
    required this.controller,
    required this.onAbrirCalendario,
  });

  final ListadoRemisionController controller;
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
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 10, bottom: 5),
              child: Text(
                'Remisiones',
                style: TextStyle(
                  fontSize: 18 * context.fontScale,
                  fontWeight: FontWeight.bold,
                  color: AppColors.text1,
                ),
              ),
            ),
            ListenableBuilder(
              listenable: controller,
              builder: (context, _) {
                final queryTrim = controller.buscarremisioncontroller.text
                    .trim();
                final fechaseleccionadaremision =
                    controller.fechaseleccionadaremision;

                if (fechaseleccionadaremision != null) {
                  return Padding(
                    padding: const EdgeInsets.only(
                      left: 10,
                      right: 10,
                      bottom: 8,
                    ),
                    child: TextField(
                      controller: controller.fechaControllerRemision,
                      readOnly: true,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14 * context.fontScale,
                      ),
                      decoration: busquedaInputDecoration(
                        context,
                        hintText: 'Seleccionar fecha',
                        prefixIcon: Icon(Icons.event_rounded, size: 22),
                        suffixIcon: IconButton(
                          onPressed: controller.clearFechaSeleccionada,
                          icon: Icon(
                            Icons.close_rounded,
                            color: AppColors.text2,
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
                    controller: controller.buscarremisioncontroller,
                    decoration: busquedaInputDecoration(
                      context,
                      hintText: 'Buscar remisión',
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        color: AppColors.text2,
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
                estadoseleccionado: controller.estadoRemisionSeleccionado,
                onEstadosSeleccionados: controller.setEstadosSeleccionados,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RemisionLista extends StatelessWidget {
  const _RemisionLista({
    required this.controller,
    required this.obra,
    required this.subtitleGrey,
    required this.onAbrirCalendario,
    required this.topPadding,
  });

  final ListadoRemisionController controller;
  // Fix: pasar Obra a /info_estructura; String no cumple DetalleRemisionGeneralPage.
  final Obra obra;
  final Color subtitleGrey;
  final Future<void> Function() onAbrirCalendario;
  final double topPadding;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final remisiones = controller.remisiones;
        final remisionesfiltradas = controller.remisionesFiltradas;
        final queryTrim = controller.buscarremisioncontroller.text.trim();
        final fechaseleccionadaremision = controller.fechaseleccionadaremision;
        final hayFiltroActivo =
            queryTrim.isNotEmpty ||
            fechaseleccionadaremision != null ||
            controller.estadoRemisionSeleccionado != null;
        final safeBottom = MediaQuery.paddingOf(context).bottom;

        if (remisiones == null) {
          // Fix: spinner solo mientras busy; si terminó con error, mostrar mensaje.
          if (controller.busy) {
            return const Center(child: CircularProgressIndicator());
          }
          final error = controller.errorMessage;
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                error ?? 'No se pudieron cargar las remisiones',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14 * context.fontScale,
                  color: AppColors.text2,
                ),
              ),
            ),
          );
        }

        return Stack(
          children: [
            Opacity(
              opacity: controller.busy ? 0.5 : 1,
              child: CustomScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                slivers: [
                  // Fix: topPadding no movía la lista porque solo vivía en el SliverToBoxAdapter comentado.
                  SliverPadding(padding: EdgeInsets.only(top: topPadding)),

                  // Fix: CustomScrollView exige hijos Sliver; Padding directo provocaba RenderViewport crash.
                  if (remisionesfiltradas.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Text(
                          hayFiltroActivo
                              ? 'No hay resultados'
                              : 'No hay remisiones',
                          style: TextStyle(
                            fontSize: 14 * context.fontScale,
                            color: AppColors.text2,
                          ),
                        ),
                      ),
                    )
                  else
                    SliverList(
                      delegate: SliverChildBuilderDelegate((context, index) {
                        final item = remisionesfiltradas[index];
                        return Padding(
                          padding: const EdgeInsets.only(
                            bottom: 10,
                            left: 10,
                            right: 10,
                          ),
                          child: _RemisionItem(
                            remision: item,
                            onTap: () {
                              context.push(
                                '/info_estructura',
                                extra: DetalleRemisionRouteArgs(
                                  remision: item,
                                  obra: obra,
                                ),
                              );
                              FocusManager.instance.primaryFocus?.unfocus();
                            },
                          ),
                        );
                      }, childCount: remisionesfiltradas.length),
                    ),
                  SliverPadding(
                    padding: EdgeInsets.only(bottom: 88 + safeBottom),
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

class _RemisionItem extends StatelessWidget {
  const _RemisionItem({required this.remision, required this.onTap});

  final Remision remision;
  final VoidCallback onTap;

  IconData _iconoEstado(EstadoRemision estado) => switch (estado) {
    EstadoRemision.todos => Icons.construction,
    EstadoRemision.creado => Icons.description_outlined,
    EstadoRemision.enTransito => Icons.schedule_rounded,
    EstadoRemision.finalizado => Icons.check_circle_outline,
    EstadoRemision.anulado => Icons.cancel_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final fontScale = context.fontScale;
    final estado = EstadoRemision.fromString(
      remision.estadoRemision.toString(),
    );
    final color = EstadoColorUtils.colorEstados(estado.code.toString());

    // Fix: franja izquierda con IntrinsicHeight+stretch; double.infinity en Row no tiene altura acotada.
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
                          _iconoEstado(estado),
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
                              'Nº ${remision.codigoRemision.toString()}',
                              style: TextStyle(
                                fontSize: 14 * fontScale,
                                fontWeight: FontWeight.w700,
                                color: AppColors.text1,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(
                                  Icons.calendar_today_outlined,
                                  size: 14,
                                  color: AppColors.text2,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  formatearFechaSinHora(remision.fechaRemision),
                                  style: TextStyle(
                                    fontSize: 12 * fontScale,
                                    color: AppColors.text2,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Container(
                        /*padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),*/
                        width: 100 * fontScale,
                        height: 30,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.1),
                          borderRadius: AppBorderRadius.circular,
                        ),
                        child: Text(
                          estadoRemisionLabel(estado),
                          style: TextStyle(
                            fontSize: 11 * fontScale,
                            fontWeight: FontWeight.w600,
                            color: color,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.chevron_right_rounded,
                        color: AppColors.secondary,
                        size: 22,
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

class Filtroboton extends StatefulWidget {
  const Filtroboton({
    super.key,
    required this.estadoseleccionado,
    required this.onEstadosSeleccionados,
  });

  final EstadoRemision? estadoseleccionado;
  final ValueChanged<EstadoRemision?> onEstadosSeleccionados;

  @override
  State<Filtroboton> createState() => _FiltrobotonState();
}

class _FiltrobotonState extends State<Filtroboton> {
  static const _filtroEstados = [
    EstadoRemision.todos,
    EstadoRemision.creado,
    EstadoRemision.enTransito,
    EstadoRemision.finalizado,
    EstadoRemision.anulado,
  ];

  bool _estaSeleccionado(EstadoRemision estado) {
    if (estado == EstadoRemision.todos) {
      return widget.estadoseleccionado == null ||
          widget.estadoseleccionado == EstadoRemision.todos;
    }
    return widget.estadoseleccionado == estado;
  }

  void _onTapEstado(EstadoRemision estado) {
    // Fix: TODOS limpia el filtro; antes guardaba código 0 y ocultaba remisiones reales.
    if (estado == EstadoRemision.todos) {
      widget.onEstadosSeleccionados(null);
      return;
    }
    final seleccionado = widget.estadoseleccionado == estado;
    widget.onEstadosSeleccionados(seleccionado ? null : estado);
  }

  // Fix: vertical conserva el diseño original; horizontal usa fila compacta con ancho repartido.
  Widget _buildPortraitFilters(BuildContext context) {
    final scale = context.scale;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SizedBox(
        height: 35 * scale,
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
          scrollDirection: Axis.horizontal,
          itemCount: _filtroEstados.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            final estado = _filtroEstados[index];
            final seleccionado = _estaSeleccionado(estado);
            final color = EstadoColorUtils.colorEstadoRemision(estado);

            return _FiltroporBoton(
              text: estadoRemisionLabel(estado),
              color: color,
              seleccionado: seleccionado,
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
                  text: estadoRemisionLabel(_filtroEstados[i]),
                  color: EstadoColorUtils.colorEstadoRemision(
                    _filtroEstados[i],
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
