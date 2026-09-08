import 'package:flutter/material.dart';

class ListaFiltroPorBotonPage extends StatelessWidget {
  const ListaFiltroPorBotonPage({
    super.key,
    required this.text,
    required this.color,
    required this.seleccionado,
    required this.textseleccionado,
    required this.ontap,
  });

  final String text;
  final Color color;
  final bool seleccionado;
  final bool textseleccionado;
  final VoidCallback ontap;

  @override
  Widget build(BuildContext context) {
    return Container(child: null);
  }
}
