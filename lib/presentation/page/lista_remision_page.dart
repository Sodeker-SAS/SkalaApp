import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/core/build_context_extension.dart';
import 'package:skala/core/di/app_composition.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domian/entities/estado_remision.dart';
import 'package:skala/domian/entities/obra.dart';
import 'package:skala/domian/entities/remision.dart';
import 'package:skala/presentation/controller/lista_remision_controller.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/theme/busqueda_input_decoration.dart';
import 'package:skala/presentation/utils/estado_color_utils.dart';
import 'package:skala/presentation/utils/estado_remision_ui.dart';
import 'package:skala/presentation/utils/fecha_format_utils.dart';
import 'package:skala/presentation/widgets/fecha_qx_picker.dart';

final _borderGrey = Color(0xFFD9D9D9);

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
      nombreObra: widget.obra.obra,
      direccion: widget.obra.direccion,
    );
  }
}

class ListadoRemisionPage extends StatefulWidget {
  const ListadoRemisionPage({
    super.key,
    required this.controller,
    required this.nombreObra,
    required this.direccion,
  });

  final ListadoRemisionController controller;
  final String nombreObra;
  final String direccion;
  @override
  State<ListadoRemisionPage> createState() => _ListadoRemisionPageState();
}

class _ListadoRemisionPageState extends State<ListadoRemisionPage> {
  ListadoRemisionController get _controller => widget.controller;
  final _subtitleGrey = AppColors.text2;
  @override
  void initState() {
    super.initState();
    _controller.cargarRemisiones();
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
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.text3,
        title: Text('Listado de Remisiones'),
        centerTitle: true,
      ),
      // Fix: encabezado fijo (búsqueda + filtros); obra y lista comparten scroll abajo.
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListenableBuilder(
            listenable: _controller,
            builder: (context, _) {
              final queryTrim = _controller.buscarremisioncontroller.text
                  .trim();
              final fechaseleccionadaremision =
                  _controller.fechaseleccionadaremision;
              // Fix: Column exige RenderBox; SliverToBoxAdapter solo vale dentro de CustomScrollView.
              return Padding(
                padding: const EdgeInsets.fromLTRB(10, 10, 10, 5),
                child: fechaseleccionadaremision != null
                    ? _RemisionBusquedaPill(
                        child: TextField(
                          controller: _controller.fechaControllerRemision,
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
                              onPressed: _controller.clearFechaSeleccionada,
                              icon: Icon(
                                Icons.close_rounded,
                                color: AppColors.text2,
                              ),
                            ),
                          ),
                        ),
                      )
                    : _RemisionBusquedaPill(
                        child: TextField(
                          controller: _controller.buscarremisioncontroller,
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
                                      _controller.clearSearch();
                                      FocusManager.instance.primaryFocus
                                          ?.unfocus();
                                    },
                                    icon: const Icon(Icons.close_rounded),
                                  ),
                                IconButton(
                                  onPressed: () => _abrirCalendario(context),
                                  icon: Icon(
                                    Icons.calendar_month_rounded,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.only(left: 5, right: 5, top: 5),
            child: ListenableBuilder(
              listenable: _controller,
              builder: (context, _) => Filtroboton(
                estadoseleccionado: _controller.estadoRemisionSeleccionado,
                onEstadosSeleccionados: _controller.setEstadosSeleccionados,
              ),
            ),
          ),
          Expanded(
            child: _RemisionLista(
              controller: _controller,
              nombreObra: widget.nombreObra,
              direccion: widget.direccion,
              subtitleGrey: _subtitleGrey,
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
    );
  }
}

// Refactor: envoltorio con sombra suave para el campo de búsqueda en píldora.
class _RemisionBusquedaPill extends StatelessWidget {
  const _RemisionBusquedaPill({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(5),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.08),
            blurRadius: 5,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(borderRadius: BorderRadius.circular(5), child: child),
    );
  }
}

class _RemisionLista extends StatelessWidget {
  const _RemisionLista({
    required this.controller,
    required this.nombreObra,
    required this.direccion,
    required this.subtitleGrey,
    required this.onAbrirCalendario,
  });

  final ListadoRemisionController controller;
  // Fix: encabezado de obra vive en _RemisionLista; StatelessWidget no expone `widget`.
  final String nombreObra;
  final String direccion;
  final Color subtitleGrey;
  final Future<void> Function() onAbrirCalendario;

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
          return const Center(child: CircularProgressIndicator());
        }

        return Stack(
          children: [
            Opacity(
              opacity: controller.busy ? 0.5 : 1,
              child: CustomScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                slivers: [
                  // Fix: CustomScrollView exige hijos Sliver; Padding directo provocaba RenderViewport crash.
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(10, 12, 10, 0),
                      child: IntrinsicHeight(
                        child: Container(
                          height: 120,
                          decoration: BoxDecoration(
                            color: AppColors.secondary.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(5),
                            border: Border.all(
                              color: AppColors.text2,
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(10),
                                child: Container(
                                  width: 100,
                                  height: 100,
                                  decoration: BoxDecoration(
                                    color: AppColors.secondary.withValues(
                                      alpha: 0.2,
                                    ),
                                    borderRadius: BorderRadius.circular(100),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Obra',
                                      style: TextStyle(
                                        fontSize: 11 * context.fontScale,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.text2,
                                        letterSpacing: 0.6,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      nombreObra,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 17 * context.fontScale,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.text1,
                                        height: 1.15,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      direccion,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 13 * context.fontScale,
                                        color: AppColors.text2,
                                        height: 1.25,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  /*SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                      child: fechaseleccionadaremision != null
                          ? _RemisionBusquedaPill(
                              child: TextField(
                                controller: controller.fechaControllerRemision,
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
                                    onPressed:
                                        controller.clearFechaSeleccionada,
                                    icon: Icon(
                                      Icons.close_rounded,
                                      color: AppColors.text2,
                                    ),
                                  ),
                                ),
                              ),
                            )
                          : _RemisionBusquedaPill(
                              child: TextField(
                                controller: controller.buscarremisioncontroller,
                                decoration: busquedaInputDecoration(
                                  context,
                                  hintText: 'Buscar remisión',
                                  prefixIcon: Icon(
                                    Icons.search_rounded,
                                    color: subtitleGrey,
                                    size: 22,
                                  ),
                                  suffixIcon: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (queryTrim.isNotEmpty)
                                        IconButton(
                                          onPressed: () {
                                            controller.clearSearch();
                                            FocusManager.instance.primaryFocus
                                                ?.unfocus();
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
                            ),
                    ),
                  ),*/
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
                    SliverList.separated(
                      itemCount: remisionesfiltradas.length,
                      separatorBuilder: (_, _) => Divider(
                        height: 1,
                        thickness: 1,
                        color: _borderGrey,
                        indent: 16,
                        endIndent: 16,
                      ),
                      itemBuilder: (context, index) {
                        final item = remisionesfiltradas[index];
                        return InkWell(
                          onTap: () {
                            context.push('/info_estructura', extra: item);
                            FocusManager.instance.primaryFocus?.unfocus();
                          },
                          child: _RemisionItem(remision: item),
                        );
                      },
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
  final Remision remision;
  const _RemisionItem({required this.remision});

  @override
  Widget build(BuildContext context) {
    final fontScale = context.fontScale;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  remision.codigoRemision.toString(),
                  style: TextStyle(
                    fontSize: 14 * fontScale,
                    fontWeight: FontWeight.bold,
                    color: AppColors.text1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  // Fix: .toString() mostraba hora/min/seg; solo fecha en listado.
                  formatearFechaSinHora(remision.fechaRemision),
                  style: TextStyle(
                    fontSize: 12 * fontScale,
                    color: AppColors.text2,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),

          SizedBox(
            width: 120,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Expanded(
                      child: Container(
                        padding: EdgeInsets.all(0),
                        decoration: BoxDecoration(
                          color: EstadoColorUtils.colorEstados(
                            remision.estadoRemision.toString(),
                          ).withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(5),
                          border: Border.all(
                            color: EstadoColorUtils.colorEstados(
                              remision.estadoRemision.toString(),
                            ),
                          ),
                        ),
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Text(
                              estadoRemisionLabel(
                                EstadoRemision.fromString(
                                  remision.estadoRemision.toString(),
                                ),
                              ),
                              style: TextStyle(
                                fontSize: 12 * fontScale,
                                fontWeight: FontWeight.bold,
                                color: EstadoColorUtils.colorEstados(
                                  remision.estadoRemision.toString(),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Material(
                  color: AppColors.secondary,
                  shape: const CircleBorder(),
                  clipBehavior: Clip.antiAlias,
                  child: SizedBox(
                    width: 36,
                    height: 36,
                    child: Icon(
                      Icons.chevron_right,
                      color: Colors.white,
                      size: 22 * fontScale,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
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
    EstadoRemision.creado,
    EstadoRemision.enTransito,
    EstadoRemision.finalizado,
    EstadoRemision.anulado,
  ];

  @override
  Widget build(BuildContext context) {
    final scale = context.scale;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SizedBox(
        height: 35 * scale,
        child: ListView.separated(
          // Fix: itemBuilder incompleto; faltaban args de _FiltroporBoton.
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
          scrollDirection: Axis.horizontal,
          itemCount: _filtroEstados.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            final estado = _filtroEstados[index];
            final seleccionado = widget.estadoseleccionado == estado;
            final color = EstadoColorUtils.colorEstados(estado.code.toString());

            return _FiltroporBoton(
              text: estadoRemisionLabel(estado),
              color: color,
              seleccionado: seleccionado,
              textseleccionado: false,
              ontap: () {
                widget.onEstadosSeleccionados(seleccionado ? null : estado);
              },
            );
          },
        ),
      ),
    );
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
      borderRadius: BorderRadius.circular(5),
      splashColor: color.withValues(alpha: 0.2),
      child: Container(
        width: 130 * scale,
        height: 50 * scale,
        decoration: BoxDecoration(
          color: seleccionado
              ? color.withValues(alpha: 0.12)
              : Color.fromARGB(255, 250, 250, 250),
          borderRadius: BorderRadius.circular(5),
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
