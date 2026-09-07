import 'package:flutter/material.dart';

// Fix: decoración del menú extraída para no superar 300 líneas en menu_page.
class MenuBackgroundDecor extends StatelessWidget {
  const MenuBackgroundDecor({super.key});

  @override
  Widget build(BuildContext context) {
    return const Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          top: -60,
          left: -50,
          child: _DecorBlob(size: 180, color: Color(0xFFE8EEF8)),
        ),
        Positioned(top: 24, right: 16, child: _DotGrid()),
      ],
    );
  }
}

class _DecorBlob extends StatelessWidget {
  const _DecorBlob({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}

class _DotGrid extends StatelessWidget {
  const _DotGrid();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 72,
      height: 56,
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 6,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
        ),
        itemCount: 24,
        itemBuilder: (_, _) => Container(
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Color(0xFFD8DEE8),
          ),
        ),
      ),
    );
  }
}
