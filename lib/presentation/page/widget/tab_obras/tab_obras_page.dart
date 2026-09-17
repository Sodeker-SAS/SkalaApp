import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/domain/entities/obra.dart';
import 'package:skala/presentation/page/widget/tab_obras/tab_faltatantes.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/theme/app_text_style.dart';
import 'package:skala/presentation/widgets/remision_header.dart';

class TabObrasPage extends StatelessWidget {
  const TabObrasPage({super.key, required this.obra});

  final Obra obra;

  @override
  Widget build(BuildContext context) {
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
          listenable: tabController,
          builder: (context, _) {
            // Fix: misma estructura que detalles de remisión — header +
            // contenido en Column, tarjeta del TabBar flotando encima en un
            // Positioned que se monta sobre el borde inferior del header.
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
                          padding: const EdgeInsets.only(top: 55),
                          // Fix: contenido pendiente por pestaña; placeholder mientras se arma.
                          child: TabBarView(
                            children: [
                              TabFaltatantes(obra: obra),
                              const Center(child: Text('Instalar')),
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
                        child: TabBar(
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
                            ),
                            _TabLabel(
                              icon: Icons.build_outlined,
                              label: 'Instalar',
                            ),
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
