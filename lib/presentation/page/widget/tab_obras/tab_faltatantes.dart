import 'package:flutter/material.dart';
import 'package:skala/core/di/remisiones_composition.dart';
import 'package:skala/domain/entities/obra.dart';
import 'package:skala/presentation/controller/lista_remision_controller.dart';
import 'package:skala/presentation/page/widget/lista_remision/remision_listado_page.dart';
import 'package:skala/presentation/theme/app_color.dart';

class TabFaltatantes extends StatefulWidget {
  const TabFaltatantes({super.key, required this.obra});

  final Obra obra;

  @override
  State<TabFaltatantes> createState() => _TabFaltatantesState();
}

class _TabFaltatantesState extends State<TabFaltatantes> {
  late final ListadoRemisionController _controller =
      createListadoRemisionController();

  @override
  void initState() {
    super.initState();
    _controller.cargarRemisiones(consecutivoObra: widget.obra.referencia);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RemisionLista(
      controller: _controller,
      obra: widget.obra,
      subtitleGrey: AppColors.textGrey,
      onAbrirCalendario: () async {},
      topPadding: 0,
    );
  }
}
