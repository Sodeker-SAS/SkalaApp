import 'package:material_ui/material_ui.dart';
import 'package:skala/presentation/controller/especificacion_remision_controller.dart';
import 'package:skala/presentation/controller/piezas_obra_controller.dart';
import 'package:skala/presentation/page/widget/tab_obras/piezas_obra_listado_page.dart';

class TabInstalar extends StatelessWidget {
  const TabInstalar({
    super.key,
    required this.controller,
    required this.specificationController,
  });

  final EspecificacionRemisionController specificationController;

  // Fix: piezas de la obra (GET /api/v1/piezas?codigo_obra=) en vez de remisiones.
  final PiezasObraController controller;

  @override
  Widget build(BuildContext context) {
    return PiezasObraListadoPage(
      controller: controller,
      specificationController: specificationController,
    );
  }
}
