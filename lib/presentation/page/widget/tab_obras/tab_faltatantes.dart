import 'package:flutter/material.dart';
import 'package:skala/domain/entities/obra.dart';
import 'package:skala/presentation/controller/lista_remision_controller.dart';
import 'package:skala/presentation/page/widget/lista_remision/remision_listado_page.dart';
import 'package:skala/presentation/theme/app_color.dart';

// Fix: controller lo crea/carga el padre (TabObrasPage) para calcular el
// badge del tab con el mismo dato que muestra esta lista.
class TabFaltatantes extends StatelessWidget {
  const TabFaltatantes({
    super.key,
    required this.obra,
    required this.controller,
    required this.onReturnFromDetail,
  });

  final Obra obra;
  final ListadoRemisionController controller;
  // Fix: el padre recarga al volver del detalle de la remisión.
  final Future<void> Function() onReturnFromDetail;

  @override
  Widget build(BuildContext context) {
    return RemisionLista(
      controller: controller,
      obra: obra,
      subtitleGrey: AppColors.textGrey,
      onAbrirCalendario: () async {},
      topPadding: 0,
      onReturnFromDetail: onReturnFromDetail,
    );
  }
}
