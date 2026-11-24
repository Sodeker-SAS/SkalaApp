import 'package:material_ui/material_ui.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/widgets/connectivity_status_icon.dart';
import 'package:skala/presentation/widgets/notification_bell_button.dart';
import 'package:skala/presentation/widgets/status_overlay_visibility.dart';

// Fix: ancho reservado (píldora wifi+campana + margen) para que los headers no queden debajo.
const statusOverlayReservedWidth = 100.0;

class ConnectivityStatusOverlay extends StatelessWidget {
  const ConnectivityStatusOverlay({
    super.key,
    required this.child,
    this.showNotificationBell = true,
    this.onTap,
  });

  final bool showNotificationBell;
  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        // Fix: el visor de fotos oculta la píldora (se superponía con su X).
        ValueListenableBuilder<int>(
          valueListenable: StatusOverlayVisibility.instance,
          builder: (context, hiddenCount, _) {
            if (hiddenCount > 0) return const SizedBox.shrink();
            return SafeArea(
              child: Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsetsGeometry.only(right: 16, left: 8),
                  // Fix: un solo contenedor (píldora) para wifi + campana.
                  child: Material(
                    color: AppColors.textWhite,
                    shape: const StadiumBorder(),
                    child: InkWell(
                      customBorder: const StadiumBorder(),
                      onTap: showNotificationBell ? onTap : null,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ConnectivityStatusIcon(),
                            if (showNotificationBell) ...const [
                              SizedBox(width: 10),
                              NotificationBellButton(),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
