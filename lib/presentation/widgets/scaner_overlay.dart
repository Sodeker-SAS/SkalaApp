import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';

// Refactor: overlay visual del escáner vive en widget dedicado; la página solo compone UI.
/// Oscurece el fondo de la cámara dejando transparente el área central de escaneo.
class ScanerOverlay extends StatefulWidget {
  const ScanerOverlay({
    super.key,
    this.overlayColor = const Color.fromARGB(88, 0, 0, 0),
    this.borderRadius = AppBorderRadius.value,
    this.cornerStrokeWidth = 6,
    this.accentColor,
    this.scanWidthFactor = 0.95,
    this.scanHeightFactor = 0.55,
    this.headerReserve = 100,
    this.bottomReserve = 100,
  });

  final Color overlayColor;
  final double borderRadius;
  final double cornerStrokeWidth;
  final Color? accentColor;

  /// Ancho del área de escaneo como fracción de la pantalla.
  final double scanWidthFactor;

  /// Alto del área de escaneo como fracción del espacio entre título y pie.
  final double scanHeightFactor;

  /// Espacio reservado bajo el safe area para Salir + título.
  final double headerReserve;

  /// Margen inferior (sin botón linterna por ahora).
  final double bottomReserve;

  @override
  State<ScanerOverlay> createState() => _ScanerOverlayState();
}

class _ScanerOverlayState extends State<ScanerOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _scanLineController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _scanLineController.dispose();
    super.dispose();
  }

  Color get _accentColor => widget.accentColor ?? AppColors.primary;

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;

    return LayoutBuilder(
      builder: (context, constraints) {
        final availableTop = topPadding + widget.headerReserve;
        final availableBottom = constraints.maxHeight - widget.bottomReserve;
        final availableHeight = math.max(0, availableBottom - availableTop);

        // Fix: ancho y alto independientes para un rectángulo más grande que el cuadrado anterior.
        final scanWidth = constraints.maxWidth * widget.scanWidthFactor;
        final scanHeight = availableHeight * widget.scanHeightFactor;
        final cornerSize = math.max(
          40.0,
          math.min(scanWidth, scanHeight) * 0.12,
        );

        final left = (constraints.maxWidth - scanWidth) / 2;
        final top = availableTop + (availableHeight - scanHeight) / 2;
        final scanRect = Rect.fromLTWH(left, top, scanWidth, scanHeight);

        return Stack(
          children: [
            CustomPaint(
              size: Size(constraints.maxWidth, constraints.maxHeight),
              painter: _ScanerOverlayPainter(
                scanRect: scanRect,
                borderRadius: widget.borderRadius,
                overlayColor: widget.overlayColor,
              ),
            ),
            Positioned.fromRect(
              rect: scanRect,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(widget.borderRadius),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _ScanCornerBracket(
                      alignment: Alignment.topLeft,
                      color: _accentColor,
                      size: cornerSize,
                      strokeWidth: widget.cornerStrokeWidth,
                      radius: widget.borderRadius,
                    ),
                    _ScanCornerBracket(
                      alignment: Alignment.topRight,
                      color: _accentColor,
                      size: cornerSize,
                      strokeWidth: widget.cornerStrokeWidth,
                      radius: widget.borderRadius,
                    ),
                    _ScanCornerBracket(
                      alignment: Alignment.bottomLeft,
                      color: _accentColor,
                      size: cornerSize,
                      strokeWidth: widget.cornerStrokeWidth,
                      radius: widget.borderRadius,
                    ),
                    _ScanCornerBracket(
                      alignment: Alignment.bottomRight,
                      color: _accentColor,
                      size: cornerSize,
                      strokeWidth: widget.cornerStrokeWidth,
                      radius: widget.borderRadius,
                    ),
                    AnimatedBuilder(
                      animation: _scanLineController,
                      builder: (context, _) {
                        final horizontalInset = scanWidth * 0.08;
                        final verticalInset = scanHeight * 0.1;
                        final travel = scanHeight - (verticalInset * 2);
                        final lineTop =
                            verticalInset +
                            (travel * _scanLineController.value);

                        return Positioned(
                          left: horizontalInset,
                          right: horizontalInset,
                          top: lineTop,
                          child: Container(
                            height: 2,
                            decoration: BoxDecoration(
                              color: _accentColor,
                              borderRadius: BorderRadius.circular(1),
                              boxShadow: [
                                BoxShadow(
                                  color: _accentColor.withValues(alpha: 0.55),
                                  blurRadius: 6,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ScanCornerBracket extends StatelessWidget {
  const _ScanCornerBracket({
    required this.alignment,
    required this.color,
    required this.size,
    required this.strokeWidth,
    required this.radius,
  });

  final Alignment alignment;
  final Color color;
  final double size;
  final double strokeWidth;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final isTop = alignment.y < 0;
    final isLeft = alignment.x < 0;

    return Align(
      alignment: alignment,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          border: Border(
            top: isTop
                ? BorderSide(color: color, width: strokeWidth)
                : BorderSide.none,
            bottom: !isTop
                ? BorderSide(color: color, width: strokeWidth)
                : BorderSide.none,
            left: isLeft
                ? BorderSide(color: color, width: strokeWidth)
                : BorderSide.none,
            right: !isLeft
                ? BorderSide(color: color, width: strokeWidth)
                : BorderSide.none,
          ),
          borderRadius: BorderRadius.only(
            topLeft: isTop && isLeft ? Radius.circular(radius) : Radius.zero,
            topRight: isTop && !isLeft ? Radius.circular(radius) : Radius.zero,
            bottomLeft: !isTop && isLeft
                ? Radius.circular(radius)
                : Radius.zero,
            bottomRight: !isTop && !isLeft
                ? Radius.circular(radius)
                : Radius.zero,
          ),
        ),
      ),
    );
  }
}

// Refactor: recorta el centro con PathOperation.difference para dejar ver la cámara.
class _ScanerOverlayPainter extends CustomPainter {
  _ScanerOverlayPainter({
    required this.scanRect,
    required this.borderRadius,
    required this.overlayColor,
  });

  final Rect scanRect;
  final double borderRadius;
  final Color overlayColor;

  @override
  void paint(Canvas canvas, Size size) {
    final fullScreen = Path()..addRect(Offset.zero & size);
    final hole = Path()
      ..addRRect(
        RRect.fromRectAndRadius(scanRect, Radius.circular(borderRadius)),
      );

    final overlay = Path.combine(PathOperation.difference, fullScreen, hole);

    canvas.drawPath(overlay, Paint()..color = overlayColor);
  }

  @override
  bool shouldRepaint(covariant _ScanerOverlayPainter oldDelegate) {
    return oldDelegate.scanRect != scanRect ||
        oldDelegate.borderRadius != borderRadius ||
        oldDelegate.overlayColor != overlayColor;
  }
}
