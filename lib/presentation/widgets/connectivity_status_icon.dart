import 'package:flutter/material.dart';
import 'package:skala/core/di/network_composition.dart';
import 'package:skala/core/network/connection_link_status.dart';
import 'package:skala/presentation/theme/app_color.dart';

class ConnectivityStatusIcon extends StatelessWidget {
  const ConnectivityStatusIcon({super.key, this.size = 24});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: offlineModeStore,
      builder: (context, _) {
        final status = offlineModeStore.linkStatus;
        return Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color.fromARGB(255, 255, 255, 255),
          ),
          child: Icon(
            status == ConnectionLinkStatus.offline
                ? Icons.wifi_off_rounded
                : Icons.wifi_rounded,
            size: size,
            color: switch (status) {
              ConnectionLinkStatus.online => AppColors.success,
              ConnectionLinkStatus.degraded => AppColors.warning,
              ConnectionLinkStatus.offline => AppColors.danger,
            },
          ),
        );
      },
    );
  }
}
