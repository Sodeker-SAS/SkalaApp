import 'package:flutter/material.dart';

extension ResponsiveScaleContext on BuildContext {
  double get scale => MediaQuery.of(this).size.width / 360;

  double get fontScale => scale.clamp(0.9, 1.2);
}
