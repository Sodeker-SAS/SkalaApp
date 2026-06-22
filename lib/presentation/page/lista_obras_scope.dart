import 'package:flutter/material.dart';
import 'package:skala/core/di/app_composition.dart';
import 'package:skala/presentation/controller/lista_obras_controller.dart';
import 'package:skala/presentation/page/lista_obras_page.dart';

// Fix: la ruta posee create/dispose del controller; la page solo lo consume.
class ListaObrasScope extends StatefulWidget {
  const ListaObrasScope({super.key});

  @override
  State<ListaObrasScope> createState() => _ListaObrasScopeState();
}

class _ListaObrasScopeState extends State<ListaObrasScope> {
  late final ListaObrasController _controller = createListaObrasController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListaObrasPage(controller: _controller);
  }
}
