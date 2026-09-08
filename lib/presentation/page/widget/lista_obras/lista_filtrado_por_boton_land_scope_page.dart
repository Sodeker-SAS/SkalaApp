import 'package:flutter/material.dart';

class ListaFiltradoPorBotonLandScopePage extends StatelessWidget {
  const ListaFiltradoPorBotonLandScopePage({
    super.key,
    required this.text,
    required this.color,
    required this.seleccionado,
    required this.height,
    required this.fontSize,
    required this.ontap,
  });

  final String text;
  final Color color;
  final bool seleccionado;
  final double height;
  final double fontSize;
  final VoidCallback ontap;

  @override
  Widget build(BuildContext context) {
    return Container(child: null);
  }
}
