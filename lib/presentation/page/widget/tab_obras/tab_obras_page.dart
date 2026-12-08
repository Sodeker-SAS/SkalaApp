import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/domain/entities/estado_remision.dart';
import 'package:skala/domain/entities/obra.dart';
import 'package:skala/presentation/controller/especificacion_remision_controller.dart';
import 'package:skala/presentation/controller/lista_remision_controller.dart';
import 'package:skala/presentation/controller/referencias_obra_controller.dart';
import 'package:skala/presentation/page/widget/seguimiento/seguimiento_page.dart';
import 'package:skala/presentation/page/widget/tab_obras/tab_faltatantes.dart';
import 'package:skala/presentation/page/widget/tab_obras/tab_instalar.dart';
import 'package:skala/presentation/page/widget/no_conformidades/noconformidades_page.dart';
import 'package:skala/presentation/page/widget/tab_obras/tab_obras_tab_bar.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/theme/busqueda_input_decoration.dart';
import 'package:skala/presentation/utils/app_route_observer.dart';
import 'package:skala/presentation/widgets/remision_header.dart';

// Fix: padding del contenido bajo la tarjeta TabBar+buscador (más alta que solo el TabBar).
const _tabObrasContentTopPadding = 120.0;
const _tabObrasContentTopPaddingSinBuscador = 62.0;
const _tabObrasRecibirIndex = 0;
const _tabObrasInstalarIndex = 1;
const _tabObrasSeguimientoIndex = 2;
const _tabObrasNoConformidadesIndex = 3;

class TabObrasPage extends StatefulWidget {
  const TabObrasPage({
    super.key,
    required this.obra,
    required this.controller,
    required this.instalarController,
    required this.specificationController,
  });

  final Obra obra;
  final ListadoRemisionController controller;
  final ReferenciasObraController instalarController;
  final EspecificacionRemisionController specificationController;

  @override
  State<TabObrasPage> createState() => _TabObrasPageState();
}

class _TabObrasPageState extends State<TabObrasPage> with RouteAware {
  ListadoRemisionController get _controller => widget.controller;

  ReferenciasObraController get _instalarController =>
      widget.instalarController;

  EspecificacionRemisionController get _specificationController =>
      widget.specificationController;

  TabController? _tabController;
  int? _lastTabIndex;

  @override
  void initState() {
    super.initState();
    // Fix: default (sin búsqueda) = en tránsito; buscando, ignora el estado.
    _controller.configurarEstadosPorDefecto({EstadoRemision.enTransito});
    _loadRemisiones();
    // Fix: codigo_obra = referencia de la obra (mismo consecutivo de remisiones).
    _instalarController.load(obraCode: widget.obra.referencia);
    _specificationController.load(obraCode: widget.obra.referencia);
  }

  // Fix: carga reutilizable; también refresca al volver del detalle.
  Future<void> _loadRemisiones() =>
      _controller.cargarRemisiones(consecutivoObra: widget.obra.referencia);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final tabController = DefaultTabController.of(context);
    if (_tabController != tabController) {
      _tabController?.removeListener(_onTabChanged);
      _tabController = tabController;
      _lastTabIndex = tabController.index;
      _tabController?.addListener(_onTabChanged);
    }
    // Fix: escuchar cuando se cierra la pantalla de encima (p. ej. /instalar).
    final route = ModalRoute.of(context);
    if (route != null) appRouteObserver.subscribe(this, route);
  }

  // Fix: al pasar a Instalar, limpiar el buscador de Recibir.
  void _onTabChanged() {
    final index = _tabController?.index;
    if (index != _tabObrasRecibirIndex) _controller.clearSearch();
    if (index != _tabObrasInstalarIndex) _instalarController.clearSearch();
    // Fix: al entrar a Instalar se refrescan las piezas (una vez por entrada;
    // el listener del TabController se dispara varias veces por cambio).
    if (index != _lastTabIndex) {
      _lastTabIndex = index;
      if (index == _tabObrasInstalarIndex) _instalarController.reload();
    }

    if (index == _tabObrasInstalarIndex) {
      _instalarController.reload();
      _specificationController.reload();
    }
  }

  // Fix: al volver de /instalar (desde card, escáner u otro origen) con el tab
  // Instalar activo, refrescar las piezas para mostrar el % nuevo.
  @override
  void didPopNext() {
    if (_tabController?.index == _tabObrasInstalarIndex) {
      _instalarController.reload();
      _specificationController.reload();
    }
  }

  @override
  void dispose() {
    appRouteObserver.unsubscribe(this);
    _tabController?.removeListener(_onTabChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final obra = widget.obra;
    final topInset = MediaQuery.paddingOf(context).top;
    final headerTotal = topInset + remisionHeaderHeight;
    final tabController = DefaultTabController.of(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        // Fix: en iOS describe el fondo; dark → hora/batería en blanco.
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        body: ListenableBuilder(
          listenable: Listenable.merge([tabController, _controller]),
          builder: (context, _) {
            // Fix: Seguimientos y No Conformidades no usan el buscador.
            final esSeguimiento =
                tabController.index == _tabObrasSeguimientoIndex ||
                tabController.index == _tabObrasNoConformidadesIndex;
            final esInstalar = tabController.index == _tabObrasInstalarIndex;
            final badgeCount = _controller.remisionesFiltradas.length;
            final searchController = esInstalar
                ? _instalarController.searchController
                : _controller.buscarremisioncontroller;
            final queryTrim = _controller.buscarremisioncontroller.text.trim();
            // Fix: Instalar ya no tiene botones de filtro; mismo alto que Recibir.
            final contentTopPadding = esSeguimiento
                ? _tabObrasContentTopPaddingSinBuscador
                : _tabObrasContentTopPadding;
            return SafeArea(
              top: false,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Column(
                    children: [
                      RemisionHeader(
                        height: headerTotal,
                        backgroundAsset: 'assets/icons/oficina.png',
                        backgroundImageHeight: 160,
                        onBack: () => context.pop(),
                        title: obra.nombreobra,
                        subtitle: obra.direccion,
                        compactTypography: true,
                      ),
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(top: contentTopPadding),
                          child: TabBarView(
                            children: [
                              TabFaltatantes(
                                obra: obra,
                                controller: _controller,
                                onReturnFromDetail: _loadRemisiones,
                              ),
                              TabInstalar(
                                controller: _instalarController,
                                specificationController:
                                    _specificationController,
                              ),
                              SeguimientoScope(
                                showHeader: false,
                                consecutivoObra: obra.referencia,
                              ),
                              // Fix: NC de la obra; desde aquí se registran.
                              NoconformidadesScope(
                                obra: obra,
                                showHeader: false,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  Positioned(
                    top: headerTotal - remisionSearchCardOverlap,
                    left: 10,
                    right: 10,
                    child: Material(
                      elevation: 6,
                      shadowColor: AppColors.secondary.withValues(alpha: 0.15),
                      borderRadius: AppBorderRadius.circular,
                      color: Colors.white,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(10, 5, 10, 5),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            TabObrasTabBar(recibirBadgeCount: badgeCount),

                            if (!esSeguimiento) ...[
                              const SizedBox(height: 8),
                              // Fix: buscador dentro del mismo card del TabBar (Recibir/Instalar).
                              Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: TextField(
                                  controller: searchController,
                                  decoration: busquedaInputDecoration(
                                    context,
                                    // Instalar busca referencias (código, serie, ubicación).
                                    hintText: esInstalar
                                        ? 'Buscar referencia (V-1, PV-2…)'
                                        : 'Buscar remisión',
                                    prefixIcon: Icon(
                                      Icons.search_rounded,
                                      color: AppColors.textGrey,
                                      size: 22,
                                    ),
                                    suffixIcon: queryTrim.isNotEmpty
                                        ? IconButton(
                                            onPressed: () {
                                              _controller.clearSearch();
                                              FocusManager.instance.primaryFocus
                                                  ?.unfocus();
                                            },
                                            icon: const Icon(
                                              Icons.close_rounded,
                                            ),
                                          )
                                        : null,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
