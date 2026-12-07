import 'package:material_ui/material_ui.dart';

class AppLifecycleSyncObserver extends WidgetsBindingObserver {
  AppLifecycleSyncObserver({required Future<int> Function() onResumed})
    : _onResumed = onResumed;

  final Future<int> Function() _onResumed;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _onResumed();
    }
  }
}
