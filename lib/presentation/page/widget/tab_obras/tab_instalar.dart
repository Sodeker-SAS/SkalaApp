import 'package:flutter/material.dart';
import 'package:skala/presentation/controller/listado_remisiones_obra_controller.dart';
import 'package:skala/presentation/page/widget/listado_estructura/remisiones_obra_listado_page.dart';

class TabInstalar extends StatelessWidget {
  const TabInstalar({super.key, required this.controller});

  final ListadoRemisionesObraController controller;

  @override
  build(BuildContext context) {
    return RemisionesObraListadoPage(controller: controller, topPadding: 0);
  }
}
