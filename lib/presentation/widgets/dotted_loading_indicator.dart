import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:skala/presentation/theme/app_color.dart';

// Fix: indicador de carga de las alertas (círculo de puntos que gira, en el
// color principal) en vez del anillo/spinner por defecto de Material.
class DottedLoadingIndicator extends StatefulWidget {
  const DottedLoadingIndicator({super.key, this.size = 80, this.color});

  final double size;
  // null = AppColors.primary.
  final Color? color;

  @override
  State<DottedLoadingIndicator> createState() => _DottedLoadingIndicatorState();
}

class _DottedLoadingIndicatorState extends State<DottedLoadingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: widget.size,
      child: CustomPaint(
        painter: _DotsPainter(
          progress: _controller,
          color: widget.color ?? AppColors.primary,
        ),
      ),
    );
  }
}

class _DotsPainter extends CustomPainter {
  _DotsPainter({required this.progress, required this.color})
    : super(repaint: progress);

  final Animation<double> progress;
  final Color color;

  static const _dotCount = 12;
  static const _minOpacity = 0.2;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final dotRadius = size.shortestSide * 0.06;
    final ringRadius = size.shortestSide / 2 - dotRadius;
    // Fix: avanza de a un punto (como el indicador de referencia), no continuo.
    final head = (progress.value * _dotCount).floor() % _dotCount;
    final paint = Paint();

    for (var i = 0; i < _dotCount; i++) {
      // Distancia hacia atrás desde la "cabeza": el más reciente es el más oscuro.
      final distance = (head - i) % _dotCount;
      final opacity = 1 - (1 - _minOpacity) * distance / (_dotCount - 1);
      final angle = -math.pi / 2 + 2 * math.pi * i / _dotCount;
      paint.color = color.withValues(alpha: opacity);
      canvas.drawCircle(
        center + Offset(math.cos(angle), math.sin(angle)) * ringRadius,
        dotRadius,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DotsPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.progress != progress;
}
