import 'package:material_ui/material_ui.dart';
import 'package:skala/presentation/page/widget/tab_obras/tab_obras_name.dart';
import 'package:skala/presentation/theme/app_color.dart';

const _visibleTabs = 3;
const _tabBarPadding = 4.0;

// Refactor: TabBar de la obra extraído de tab_obras_page.dart (≤300 líneas).
// Fix: 4 tabs con scroll horizontal; cada uno mide 1/3 de la barra, así
// siempre se ven 3 y al ir a No Conformidades se esconde Recibir.
class TabObrasTabBar extends StatelessWidget {
  const TabObrasTabBar({super.key, required this.recibirBadgeCount});

  final int recibirBadgeCount;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final tabWidth =
            (constraints.maxWidth - _tabBarPadding * 2) / _visibleTabs;
        return TabBar(
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          onTap: (_) => FocusManager.instance.primaryFocus?.unfocus(),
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
            TabLabel(
              width: tabWidth,
              icon: Icons.move_to_inbox_outlined,
              label: 'Recibir',
              badgeCount: recibirBadgeCount > 0 ? recibirBadgeCount : null,
            ),
            TabLabel(
              width: tabWidth,
              icon: Icons.build_outlined,
              label: 'Instalar',
            ),
            TabLabel(
              width: tabWidth,
              icon: Icons.message,
              label: 'Seguimientos',
            ),
            TabLabel(
              width: tabWidth,
              icon: Icons.report_problem_outlined,
              label: 'No Conformidades',
            ),
          ],
        );
      },
    );
  }
}
