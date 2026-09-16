import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/core/build_context_extension.dart';
import 'package:skala/core/di/app_composition.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domain/entities/obra.dart';
import 'package:skala/presentation/controller/lista_remision_controller.dart';
import 'package:skala/presentation/page/widget/lista_remision/remision_filtro_por_boton_landscape_page.dart';
import 'package:skala/presentation/page/widget/lista_remision/remision_listado_page.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/theme/busqueda_input_decoration.dart';
import 'package:skala/presentation/widgets/fecha_qx_picker.dart';
import 'package:skala/presentation/widgets/remision_header.dart';

// Fix: padding superior del listado bajo la tarjeta de búsqueda; la tarjeta de remisiones es más alta (título + filtros).
const _listaRemisionTopPadding = 155.0;

// Fix: al volver de info_estructura GoRouter recreaba el controller en el builder
// y remisiones quedaba null sin recargar; el scope conserva el controller en State.
class ListadoRemisionScope extends StatefulWidget {
  // Fix: rol conductor no tiene una Obra fija; lista "Mis remisiones" por identificación.
  const ListadoRemisionScope({
    super.key,
    this.obra,
    this.identificacionConductor,
  }) : assert(
         obra != null || identificacionConductor != null,
         'Se requiere obra o identificacionConductor',
       );

  final Obra? obra;
  final String? identificacionConductor;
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
      identificacionConductor: widget.identificacionConductor,
    );
  }
}

class ListadoRemisionPage extends StatefulWidget {
  const ListadoRemisionPage({
    super.key,
    required this.controller,
    this.obra,
    this.identificacionConductor,
  });

  final ListadoRemisionController controller;
  // Fix: Obra completa para header y DetalleRemisionRouteArgs (General exige Obra);
  // null cuando el listado es "Mis remisiones" del conductor (varias obras).
  final Obra? obra;
  final String? identificacionConductor;
  @override
  State<ListadoRemisionPage> createState() => _ListadoRemisionPageState();
}

class _ListadoRemisionPageState extends State<ListadoRemisionPage> {
  ListadoRemisionController get _controller => widget.controller;
  final _subtitleGrey = AppColors.textGrey;
  @override
  void initState() {
    super.initState();
    final identificacion = widget.identificacionConductor;
    if (identificacion != null) {
      _controller.cargarRemisionesPorConductor(identificacion: identificacion);
    } else {
      _controller.cargarRemisiones(consecutivoObra: widget.obra!.referencia);
    }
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
                  title: widget.obra?.nombreobra ?? 'Remisiones',

                  ///subtitle: widget.obra?.direccion ?? 'Todas tus remisiones asignadas',
                  showLocationIcon: widget.obra != null,
                ),
                Expanded(
                  child: RemisionLista(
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
        // Fix: escanear código pasó a la lista de obras; "Mis remisiones" (conductor) ya no lo tiene.
        floatingActionButton: widget.identificacionConductor != null
            ? null
            : SizedBox(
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
                  icon: Icon(
                    Icons.qr_code_scanner,
                    size: 30,
                    color: AppColors.textWhite,
                  ),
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
                  color: AppColors.textBlack,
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
                    controller: controller.buscarremisioncontroller,
                    decoration: busquedaInputDecoration(
                      context,
                      hintText: 'Buscar remisión',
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
