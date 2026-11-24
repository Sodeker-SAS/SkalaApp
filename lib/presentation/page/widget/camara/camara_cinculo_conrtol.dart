import 'package:material_ui/material_ui.dart';

class CamaraCinculoConrtol extends StatelessWidget {
  const CamaraCinculoConrtol({
    super.key,
    required this.child,
    required this.onTap,
    this.size = 44,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.55),
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: size,
          height: size,
          child: Center(child: child),
        ),
      ),
    );
  }
}
