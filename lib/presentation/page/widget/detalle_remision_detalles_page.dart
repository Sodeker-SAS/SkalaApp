import 'package:flutter/material.dart';

class DetalleRemisionDetallesPage extends StatefulWidget {
  const DetalleRemisionDetallesPage({super.key});
  @override
  State<DetalleRemisionDetallesPage> createState() =>
      _DetalleRemisionDetallesPageState();
}

class _DetalleRemisionDetallesPageState
    extends State<DetalleRemisionDetallesPage> {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          Expanded(
            child: _ArticulosLista(
              op: 1,
              descripcion: 'Descripcion',
              cantidad: 1,
              cantidadArt: 1,
              articulos: 'Articulos',
            ),
          ),
        ],
      ),
    );
  }
}

class _ArticulosLista extends StatelessWidget {
  const _ArticulosLista({
    required this.op,
    required this.descripcion,
    required this.cantidad,
    required this.cantidadArt,
    required this.articulos,
  });

  final int op;
  final String descripcion;
  final int cantidad;
  final int cantidadArt;
  final String articulos;
  @override
  Widget build(BuildContext context) {
    return Container(child: Text('Articulos'));
  }
}
