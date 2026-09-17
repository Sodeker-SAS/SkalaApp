import 'package:flutter/material.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/theme/app_text_style.dart';

class TabObrasPage extends StatelessWidget {
  const TabObrasPage({super.key});

  @override
  Widget build(BuildContext context) {
    final tabController = DefaultTabController.of(context);
    return ListenableBuilder(
      listenable: tabController,
      builder: (context, _) {
        return Material(
          elevation: 6,
          shadowColor: AppColors.secondary.withValues(alpha: 0.15),
          borderRadius: AppBorderRadius.circular,
          color: Colors.white,
          child: Padding(
            padding: EdgeInsetsGeometry.fromLTRB(10, 5, 10, 5),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TabBar(
                  onTap: (_) => FocusManager.instance.primaryFocus?.unfocus(),
                  dividerColor: Colors.transparent,
                  indicator: BoxDecoration(
                    color: AppColors.textWhite,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  labelColor: AppColors.textWhite,
                  unselectedLabelColor: AppColors.textGrey,
                  labelPadding: EdgeInsets.all(4),
                  overlayColor: WidgetStatePropertyAll(Colors.transparent),
                  splashFactory: NoSplash.splashFactory,
                  tabs: [
                    _TabLabel(
                      icon: Icons.move_to_inbox_outlined,
                      label: 'Recibir',
                    ),
                    _TabLabel(icon: Icons.build_outlined, label: 'Instalar'),
                  ],
                ),
              ],
            ),
          ),
        );
      },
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
