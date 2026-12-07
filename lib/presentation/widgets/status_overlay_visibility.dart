import 'package:flutter/scheduler.dart';
import 'package:flutter/foundation.dart';

class StatusOverlayVisibility extends ValueNotifier<int> {
  StatusOverlayVisibility._() : super(0);

  static final StatusOverlayVisibility instance = StatusOverlayVisibility._();

  bool get isHidden => value > 0;

  void requestHide() => _update(1);

  void releaseHide() => _update(-1);

  void _update(int delta) {
    SchedulerBinding.instance.addPostFrameCallback((_) {
      final next = value + delta;
      value = next < 0 ? 0 : next;
    });
    SchedulerBinding.instance.ensureVisualUpdate();
  }
}
