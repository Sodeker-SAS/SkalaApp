import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/domian/entities/remision.dart';
import 'package:skala/presentation/page/widget/detalle_remision_detalles_page.dart';
import 'package:skala/presentation/page/widget/detalle_remision_general_page.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/widgets/remision_header.dart';

const _listaRemisionTopPadding = 40.0;

class InfoEstructuraPage extends StatefulWidget {
  const InfoEstructuraPage({super.key, required this.remision});

  final Remision remision;

  @override
  State<InfoEstructuraPage> createState() => _InfoEstructuraPageState();
}

class _InfoEstructuraPageState extends State<InfoEstructuraPage> {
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
        length: 2,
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
                    subtitle: 'Nº ${widget.remision.codigoRemision}',
                    compactTypography: true,
                  ),
                  Expanded(
                    child: _TabInfo(topPadding: _listaRemisionTopPadding),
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
          // Fix: fondo del botón activo con indicator; icono/texto heredan labelColor del TabBar.
          dividerColor: Colors.transparent,
          indicatorSize: TabBarIndicatorSize.tab,
          indicator: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(8),
          ),
          labelColor: AppColors.text3,
          unselectedLabelColor: AppColors.text2,
          labelPadding: EdgeInsets.zero,
          padding: const EdgeInsets.all(4),
          overlayColor: const WidgetStatePropertyAll(Colors.transparent),
          splashFactory: NoSplash.splashFactory,
          tabs: const [
            _TabLabel(icon: Icons.dashboard_outlined, label: 'General'),
            _TabLabel(icon: Icons.list_alt_outlined, label: 'Detalles'),
          ],
        ),
      ),
    );
  }
}

class _TabInfo extends StatelessWidget {
  const _TabInfo({required this.topPadding});
  final double topPadding;

  @override
  Widget build(BuildContext context) {
    // Fix: TabBarView dentro de SliverToBoxAdapter recibe altura infinita y revienta el layout.
    // Padding + Expanded arriba acotan la altura; el scroll vive en cada pestaña si hace falta.
    return Padding(
      padding: EdgeInsets.only(top: topPadding),
      child: const TabBarView(
        children: [DetalleRemisionGeneralPage(), DetalleRemisionDetallesPage()],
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
        children: [Icon(icon, size: 18), const SizedBox(width: 6), Text(label)],
      ),
    );
  }
}
