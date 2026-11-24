import 'package:material_ui/material_ui.dart';
import 'package:skala/presentation/controller/detalles_remision_detalles_controller.dart';
import 'package:skala/presentation/page/widget/detalles_remision/detalles/detalles_busqueda_articulos_page.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/theme/app_text_style.dart';

const detallesTabBarOnlyTopPadding = 55.0;
const detallesTabBarWithSearchTopPadding = 120.0;
const detallesTabDetallesIndex = 1;
const detallesTabHabilitado = false;

// Fix: buscador dentro de la tarjeta del TabBar (fijo); solo visible en pestaña DETALLES.
class DetallesTabBarCardPage extends StatelessWidget {
  const DetallesTabBarCardPage({
    super.key,
    required this.detallesController,
    this.articleCount = 0,
  });

  final DetallesRemisionDetallesController detallesController;
  // Fix: badge del tab DETALLES con el total de artículos de la remisión.
  final int articleCount;

  @override
  Widget build(BuildContext context) {
    final tabController = DefaultTabController.of(context);

    return ListenableBuilder(
      listenable: tabController,
      builder: (context, _) {
        final showSearch =
            detallesTabHabilitado &&
            tabController.index == detallesTabDetallesIndex;

        return Material(
          elevation: 6,
          shadowColor: AppColors.secondary.withValues(alpha: 0.15),
          borderRadius: AppBorderRadius.circular,
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 5, 10, 5),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Fix: 4 tabs con scroll horizontal; cada uno mide 1/3 de la
                // barra, así siempre se ven 3 y al ir a NO CONFORMIDADES se
                // esconde GENERAL a la izquierda.
                LayoutBuilder(
                  builder: (context, constraints) => _buildTabBar(
                    (constraints.maxWidth - _tabBarPadding * 2) / _visibleTabs,
                  ),
                ),
                if (showSearch)
                  DetallesBusquedaArticulosPage(
                    detallesController: detallesController,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTabBar(double tabWidth) {
    return TabBar(
      isScrollable: true,
      tabAlignment: TabAlignment.start,
      // Fix: quitar foco al tocar pestaña; el listener del TabController cubre el swipe.
      onTap: (_) => FocusManager.instance.primaryFocus?.unfocus(),
      // Fix: fondo del botón activo con indicator; icono/texto heredan labelColor del TabBar.
      dividerColor: Colors.transparent,
      indicatorSize: TabBarIndicatorSize.tab,
      indicator: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(8),
      ),
      labelColor: AppColors.textWhite,
      unselectedLabelColor: AppColors.textGrey,
      labelPadding: EdgeInsets.zero,
      padding: const EdgeInsets.all(_tabBarPadding),
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      splashFactory: NoSplash.splashFactory,
      tabs: [
        _TabLabel(
          width: tabWidth,
          icon: Icons.dashboard_rounded,
          label: 'GENERAL',
        ),
        _TabLabel(
          width: tabWidth,
          icon: Icons.list_alt_outlined,
          label: 'DETALLES',
          badgeCount: articleCount > 0 ? articleCount : null,
        ),
        _TabLabel(width: tabWidth, icon: Icons.message, label: 'SEGUIMIENTO'),
        _TabLabel(
          width: tabWidth,
          icon: Icons.report_problem_outlined,
          label: 'NO CONFORMIDADES',
        ),
      ],
    );
  }
}

const _visibleTabs = 3;
const _tabBarPadding = 4.0;

class _TabLabel extends StatelessWidget {
  const _TabLabel({
    required this.width,
    required this.icon,
    required this.label,
    this.badgeCount,
  });

  final double width;
  final IconData icon;
  final String label;
  final int? badgeCount;

  @override
  Widget build(BuildContext context) {
    return Tab(
      height: 40,
      child: SizedBox(
        width: width,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15),
            const SizedBox(width: 6),
            // Fix: textos largos en 1/3 del ancho → puntos suspensivos, no overflow.
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: AppFontSizes.caption),
              ),
            ),
            if (badgeCount != null) ...[
              const SizedBox(width: 6),
              // Fix: contador tipo badge en tab DETALLES (referencia UI remisión).
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.danger,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$badgeCount',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: AppFontSizes.caption,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// Fix: al cambiar de pestaña el TextField de Detalles conservaba foco y el IME seguía visible.
class DismissKeyboardOnTabChange extends StatefulWidget {
  const DismissKeyboardOnTabChange({super.key, required this.child});

  final Widget child;

  @override
  State<DismissKeyboardOnTabChange> createState() =>
      _DismissKeyboardOnTabChangeState();
}

class _DismissKeyboardOnTabChangeState
    extends State<DismissKeyboardOnTabChange> {
  TabController? _tabController;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final controller = DefaultTabController.of(context);
    if (_tabController != controller) {
      _tabController?.removeListener(_onTabChanged);
      _tabController = controller;
      _tabController?.addListener(_onTabChanged);
    }
  }

  void _onTabChanged() {
    if (_tabController?.indexIsChanging ?? false) {
      FocusManager.instance.primaryFocus?.unfocus();
    }
  }

  @override
  void dispose() {
    _tabController?.removeListener(_onTabChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
