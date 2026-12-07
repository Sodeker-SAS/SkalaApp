import 'package:material_ui/material_ui.dart';
import 'package:skala/core/di/app_composition.dart';
import 'package:skala/core/network/connection_link_status.dart';
import 'package:skala/presentation/theme/app_color.dart';

// Fix: solo el ícono; el contenedor blanco lo pone ConnectivityStatusOverlay.
class ConnectivityStatusIcon extends StatelessWidget {
  const ConnectivityStatusIcon({super.key, this.size = 24});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: offlineModeStore,
      builder: (context, _) {
        final status = offlineModeStore.linkStatus;
        return Icon(
          status == ConnectionLinkStatus.offline
              ? Icons.wifi_off_rounded
              : Icons.wifi_rounded,
          size: size,
          color: switch (status) {
            ConnectionLinkStatus.online => AppColors.success,
            ConnectionLinkStatus.degraded => AppColors.warning,
            ConnectionLinkStatus.offline => AppColors.danger,
          },
        );
      },
    );
  }
}
