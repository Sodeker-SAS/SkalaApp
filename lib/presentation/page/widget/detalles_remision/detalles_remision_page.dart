import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/core/di/app_composition.dart';
import 'package:skala/domian/entities/detalles_remision/detalles_remision_general.dart';
import 'package:skala/domian/entities/obra.dart';
import 'package:skala/domian/entities/remision.dart';
import 'package:skala/presentation/controller/detalles_remision/detalles_remision_detalles_controller.dart';
import 'package:skala/presentation/controller/detalles_remision_controller.dart';
import 'package:skala/presentation/controller/seguimiento_controller.dart';
import 'package:skala/presentation/page/seguimiento_page.dart';
import 'package:skala/presentation/page/widget/detalle_remision_detalles_page.dart';
import 'package:skala/presentation/page/widget/detalle_remision_general_page.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/widgets/remision_header.dart';

const _listaRemisionTopPadding = 55.0;

// Fix: GoRouter extra lleva Remision + Obra; DetalleRemisionGeneralPage exige Obra (no String).
class DetalleRemisionRouteArgs {
  const DetalleRemisionRouteArgs({required this.remision, required this.obra});

  final Remision remision;
  final Obra obra;
}

// Fix: el scope crea/dispose el controller; la page solo consume datos cargados.
class InfoEstructuraScope extends StatefulWidget {
  const InfoEstructuraScope({
    super.key,
    required this.remision,
    required this.obra,
  });

  final Remision remision;
  final Obra obra;

  @override
  State<InfoEstructuraScope> createState() => _InfoEstructuraScopeState();
}

class _InfoEstructuraScopeState extends State<InfoEstructuraScope> {
  late final InfoEstucturaController _controller =
      createInfoEstructuraController();
  // Fix: estado RECIBIDO y color del botón CANTIDAD en controller de la pestaña Detalles.
  late final DetallesRemisionDetallesController _detallesController =
      createDetallesRemisionDetallesController();
  // Fix: tab Seguimiento filtra publicaciones por el código de esta remisión.
  late final SeguimientoController _seguimientoController =
      createSeguimientoController(
        codigoRemisionContexto: widget.remision.codigoRemision,
      );

  @override
  void initState() {
    super.initState();
    final consecutivo = widget.remision.codigoRemision;
    // Fix: GET /api/v1/remision/{consecutivo} para GENERAL + DETALLES.
    _controller.cargarInfoEstructura(consecutivo: consecutivo);
    _controller.cargarDetallesRemisionDetalles(consecutivo: consecutivo);
    // Fix: leer firma del cache para mostrarla en GENERAL al entrar a la remisión.
    _controller.cargarFirmaLocal();
    _seguimientoController.cargarPublicaciones();
  }

  @override
  void dispose() {
    _controller.dispose();
    _detallesController.dispose();
    _seguimientoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return InfoEstructuraPage(
      controller: _controller,
      detallesController: _detallesController,
      seguimientoController: _seguimientoController,
      remision: widget.remision,
      obra: widget.obra,
    );
  }
}

class InfoEstructuraPage extends StatelessWidget {
  const InfoEstructuraPage({
    super.key,
    required this.controller,
    required this.detallesController,
    required this.seguimientoController,
    required this.remision,
    required this.obra,
  });

  final InfoEstucturaController controller;
  final DetallesRemisionDetallesController detallesController;
  final SeguimientoController seguimientoController;
  final Remision remision;
  final Obra obra;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final detalle = controller.detalleRemisionGeneral;

        if (detalle == null) {
          // Fix: spinner solo mientras busy; si terminó con error, mostrar mensaje.
          if (controller.busy) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  controller.errorMessage ??
                      'No se pudo cargar el detalle de la remisión',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        }

        return _InfoEstructuraContent(
          controller: controller,
          detallesController: detallesController,
          seguimientoController: seguimientoController,
          remision: remision,
          obra: obra,
          detalleRemisionGeneral: detalle,
        );
      },
    );
  }
}

class _InfoEstructuraContent extends StatelessWidget {
  const _InfoEstructuraContent({
    required this.controller,
    required this.detallesController,
    required this.seguimientoController,
    required this.remision,
    required this.obra,
    required this.detalleRemisionGeneral,
  });

  final InfoEstucturaController controller;
  final DetallesRemisionDetallesController detallesController;
  final SeguimientoController seguimientoController;
  final Remision remision;
  final Obra obra;
  final DetalleRemisionGeneral detalleRemisionGeneral;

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
      // Fix: TabBar exige TabController; DefaultTabController cubre barra y futuro TabBarView.
      child: DefaultTabController(
        length: 3,
        // Fix: al cambiar de pestaña (tap o swipe) el TextField de Detalles conservaba foco y el IME seguía visible.
        child: _DismissKeyboardOnTabChange(
          child: Scaffold(
            backgroundColor: remisionBodyBackground,
            body: Stack(
              clipBehavior: Clip.none,
              children: [
                Column(
                  children: [
                    RemisionHeader(
                      height: headerTotal,
                      backgroundAsset: 'assets/icons/oficina.png',
                      backgroundImageHeight: 160,
                      onBack: () => context.pop(),
                      title: 'REMISIÓN DE DESPACHO',
                      subtitle: 'Nº ${remision.codigoRemision}',
                      compactTypography: true,
                    ),
                    Expanded(
                      child: _TabInfo(
                        topPadding: _listaRemisionTopPadding,
                        controller: controller,
                        detallesController: detallesController,
                        seguimientoController: seguimientoController,
                        obra: obra,
                        remision: remision,
                        detalleRemisionGeneral: detalleRemisionGeneral,
                      ),
                    ),
                  ],
                ),
                Positioned(
                  top: headerTotal - remisionSearchCardOverlap,
                  left: 10,
                  right: 10,
                  child: const _TabDetalles(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TabDetalles extends StatelessWidget {
  const _TabDetalles();

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 6,
      shadowColor: AppColors.secondary.withValues(alpha: 0.15),
      borderRadius: AppBorderRadius.circular,
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 5, 10, 5),
        child: TabBar(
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
          padding: const EdgeInsets.all(4),
          overlayColor: const WidgetStatePropertyAll(Colors.transparent),
          splashFactory: NoSplash.splashFactory,
          tabs: const [
            _TabLabel(icon: Icons.dashboard_rounded, label: 'GENERAL'),
            _TabLabel(icon: Icons.list_alt_outlined, label: 'DETALLES'),
            _TabLabel(icon: Icons.message, label: 'SEGUIMIENTO'),
          ],
        ),
      ),
    );
  }
}

class _TabInfo extends StatelessWidget {
  const _TabInfo({
    required this.topPadding,
    required this.controller,
    required this.detallesController,
    required this.seguimientoController,
    required this.obra,
    required this.remision,
    required this.detalleRemisionGeneral,
  });

  final double topPadding;
  final InfoEstucturaController controller;
  final DetallesRemisionDetallesController detallesController;
  final SeguimientoController seguimientoController;
  final Obra obra;
  final Remision remision;
  final DetalleRemisionGeneral detalleRemisionGeneral;

  @override
  Widget build(BuildContext context) {
    // Fix: TabBarView dentro de SliverToBoxAdapter recibe altura infinita y revienta el layout.
    // Padding + Expanded arriba acotan la altura; el scroll vive en cada pestaña si hace falta.
    return Padding(
      padding: EdgeInsets.only(top: topPadding),
      child: TabBarView(
        children: [
          DetalleRemisionGeneralPage(
            obra: obra,
            remision: remision,
            detalleRemisionGeneral: detalleRemisionGeneral,
            firmaTransportado: controller.firmaTransportado,
            firmaRecibida: controller.firmaRecibida,
          ),
          DetalleRemisionDetallesPage(
            controller: controller,
            detallesController: detallesController,
          ),
          // Fix: el shell de DetallesRemision ya muestra RemisionHeader; evita header duplicado en el tab.
          SeguimientoPage(
            showHeader: false,
            seguimientoController: seguimientoController,
          ),
        ],
      ),
    );
  }
}

class _TabLabel extends StatelessWidget {
  const _TabLabel({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Tab(
      height: 40,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}

// Fix: DefaultTabController no oculta el teclado al cambiar de pestaña; listener + onTap en TabBar.
class _DismissKeyboardOnTabChange extends StatefulWidget {
  const _DismissKeyboardOnTabChange({required this.child});

  final Widget child;

  @override
  State<_DismissKeyboardOnTabChange> createState() =>
      _DismissKeyboardOnTabChangeState();
}

class _DismissKeyboardOnTabChangeState
    extends State<_DismissKeyboardOnTabChange> {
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
