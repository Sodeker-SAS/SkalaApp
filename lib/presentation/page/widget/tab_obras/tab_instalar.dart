import 'package:material_ui/material_ui.dart';
import 'package:skala/presentation/controller/especificacion_remision_controller.dart';
import 'package:skala/presentation/controller/referencias_obra_controller.dart';
import 'package:skala/presentation/page/widget/instalacion_referencia/referencias_obra_listado.dart';
import 'package:skala/presentation/page/widget/tab_obras/especificacion_instalar_card.dart';

class TabInstalar extends StatelessWidget {
  const TabInstalar({
    super.key,
    required this.controller,
    required this.specificationController,
  });

  final EspecificacionRemisionController specificationController;

  // Instalación por referencia arquitectónica: referencias → unidades.
  final ReferenciasObraController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: specificationController,
      builder: (context, _) {
        final specification = specificationController.specification;
        return ReferenciasObraListado(
          controller: controller,
          header: specification == null
              ? null
              : Padding(
                  padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                  child: EspecificacionInstalarCard(
                    specification: specification,
                    onAfterInstall: () async {
                      await Future.wait([
                        controller.reload(),
                        specificationController.reload(),
                      ]);
                    },
                  ),
                ),
        );
      },
    );
  }
}
