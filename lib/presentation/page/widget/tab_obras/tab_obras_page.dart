import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/core/di/remisiones_composition.dart';
import 'package:skala/domain/entities/estado_remision.dart';
import 'package:skala/domain/entities/obra.dart';
import 'package:skala/presentation/controller/lista_remision_controller.dart';
import 'package:skala/presentation/controller/listado_remisiones_obra_controller.dart';
import 'package:skala/presentation/page/widget/seguimiento/seguimiento_page.dart';
import 'package:skala/presentation/page/widget/tab_obras/tab_faltatantes.dart';
import 'package:skala/presentation/page/widget/tab_obras/tab_instalar.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/theme/app_text_style.dart';
import 'package:skala/presentation/theme/busqueda_input_decoration.dart';
import 'package:skala/presentation/widgets/remision_header.dart';

// Fix: padding del contenido bajo la tarjeta TabBar+buscador (más alta que solo el TabBar).
const _tabObrasContentTopPadding = 120.0;
const _tabObrasContentTopPaddingSinBuscador = 62.0;
const _tabObrasRecibirIndex = 0;
const _tabObrasInstalarIndex = 1;
const _tabObrasSeguimientoIndex = 2;

class TabObrasPage extends StatefulWidget {
  const TabObrasPage({super.key, required this.obra});

  final Obra obra;

  @override
  State<TabObrasPage> createState() => _TabObrasPageState();
}

class _TabObrasPageState extends State<TabObrasPage> {
  // Fix: controller vive acá para que el badge del tab "Recibir" use el
  // mismo dato (en tránsito) que ve TabFaltatantes, sin cargar dos veces.
  late final ListadoRemisionController _controller =
      createListadoRemisionController();

  late final ListadoRemisionesObraController _instalarController =
      createListadoRemisionesObraController();

  TabController? _tabController;

  @override
  void initState() {
    super.initState();
    // Fix: default (sin búsqueda) = en tránsito; buscando, ignora el estado.
    _controller.configurarEstadosPorDefecto({EstadoRemision.enTransito});
    _loadRemisiones();
    _instalarController.cargarRemisiones(
      consecutivoObra: widget.obra.referencia,
    );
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
      _tabController?.addListener(_onTabChanged);
    }
  }

  // Fix: al pasar a Instalar, limpiar el buscador de Recibir.
  void _onTabChanged() {
    final index = _tabController?.index;
    if (index != _tabObrasRecibirIndex) _controller.clearSearch();
    if (index != _tabObrasInstalarIndex) _instalarController.clearSearch();
  }

  @override
  void dispose() {
    _tabController?.removeListener(_onTabChanged);
    _controller.dispose();
    _instalarController.dispose();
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
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        body: ListenableBuilder(
          listenable: Listenable.merge([tabController, _controller]),
          builder: (context, _) {
            final esSeguimiento =
                tabController.index == _tabObrasSeguimientoIndex;
            final esInstalar = tabController.index == _tabObrasInstalarIndex;
            final badgeCount = _controller.remisionesFiltradas.length;
            final searchController = esInstalar
                ? _instalarController.buscarController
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
                              TabInstalar(controller: _instalarController),
                              SeguimientoScope(
                                showHeader: false,
                                consecutivoObra: obra.referencia,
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
                            TabBar(
                              onTap: (_) =>
                                  FocusManager.instance.primaryFocus?.unfocus(),
                              dividerColor: Colors.transparent,
                              indicatorSize: TabBarIndicatorSize.tab,
                              indicator: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              labelColor: AppColors.textWhite,
                              unselectedLabelColor: AppColors.textGrey,
                              labelPadding: EdgeInsets.zero,
                              padding: const EdgeInsets.all(4),
                              overlayColor: const WidgetStatePropertyAll(
                                Colors.transparent,
                              ),
                              splashFactory: NoSplash.splashFactory,
                              tabs: [
                                _TabLabel(
                                  icon: Icons.move_to_inbox_outlined,
                                  label: 'Recibir',
                                  badgeCount: badgeCount > 0
                                      ? badgeCount
                                      : null,
                                ),
                                _TabLabel(
                                  icon: Icons.build_outlined,
                                  label: 'Instalar',
                                ),
                                _TabLabel(
                                  icon: Icons.message,
                                  label: 'Seguimientos',
                                ),
                              ],
                            ),

                            if (!esSeguimiento) ...[
                              const SizedBox(height: 8),
                              // Fix: buscador dentro del mismo card del TabBar (Recibir/Instalar).
                              Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: TextField(
                                  controller: searchController,
                                  decoration: busquedaInputDecoration(
                                    context,
                                    hintText: 'Buscar remisión',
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
                            // Fix: botones de filtro por avance ocultos en Instalar;
                            // filtroAvance queda en null (TODOS).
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

class _TabLabel extends StatelessWidget {
  const _TabLabel({required this.icon, required this.label, this.badgeCount});

  final IconData icon;
  final String label;
  final int? badgeCount;

  @override
  Widget build(BuildContext context) {
    return Tab(
      height: 40,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15),
          SizedBox(width: 6),
          Text(label, style: TextStyle(fontSize: AppFontSizes.caption)),
          if (badgeCount != null) ...[
            const SizedBox(width: 6),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.danger,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$badgeCount',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: AppFontSizes.caption,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
