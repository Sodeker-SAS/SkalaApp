import 'package:material_ui/material_ui.dart';
import 'package:skala/presentation/controller/referencias_obra_controller.dart';
import 'package:skala/presentation/page/widget/instalacion_referencia/referencias_obra_listado.dart';

/// Pestaña Instalar de la obra: referencias arquitectónicas → unidades.
class TabInstalar extends StatelessWidget {
  const TabInstalar({super.key, required this.controller});

  final ReferenciasObraController controller;

  @override
  Widget build(BuildContext context) {
    return ReferenciasObraListado(controller: controller);
  }
}
