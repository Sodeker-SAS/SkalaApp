import 'package:material_ui/material_ui.dart';

/// Quita el efecto de estiramiento (Android 12+) y el brillo de overscroll
/// en toda la app: al llegar al borde de una lista los componentes ya no
/// se deforman. El rebote de iOS (BouncingScrollPhysics) se conserva.
class NoStretchScrollBehavior extends MaterialScrollBehavior {
  const NoStretchScrollBehavior();

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return child;
  }
}
