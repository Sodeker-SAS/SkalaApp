import 'package:flutter/material.dart';
import 'package:skala/presentation/widgets/connectivity_status_icon.dart';

class ConnectivityStatusOverlay extends StatelessWidget {
  const ConnectivityStatusOverlay({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        SafeArea(
          child: Align(
            alignment: Alignment.topRight,
            child: Padding(
              padding: const EdgeInsetsGeometry.only(right: 16, left: 8),
              child: ConnectivityStatusIcon(),
            ),
          ),
        ),
      ],
    );
  }
}
