import 'package:material_ui/material_ui.dart';
import 'package:skala/core/di/app_composition.dart';
import 'package:skala/core/di/especificaciones_composition.dart';
import 'package:skala/core/di/instalacion_referencia_composition.dart';
import 'package:skala/domain/entities/obra.dart';
import 'package:skala/presentation/controller/especificacion_remision_controller.dart';
import 'package:skala/presentation/controller/lista_remision_controller.dart';
import 'package:skala/presentation/controller/referencias_obra_controller.dart';
import 'package:skala/presentation/page/widget/tab_obras/tab_obras_page.dart';

class TabObrasScope extends StatefulWidget {
  const TabObrasScope({super.key, required this.obra});

  final Obra obra;

  @override
  State<TabObrasScope> createState() => _TabObrasScopeState();
}

class _TabObrasScopeState extends State<TabObrasScope> {
  // Fix: un solo controller de Recibir para que el badge del tab use el mismo
  // dato (en tránsito) que ve TabFaltatantes, sin cargar dos veces.
  late final ListadoRemisionController _controller =
      createListadoRemisionController();

  // Instalar por referencia arquitectónica (GET /obras/{codigo}/referencias).
  late final ReferenciasObraController _instalarController =
      createReferenciasObraController();

  late final EspecificacionRemisionController
  _especificacionRemisionController = createEspecificacionRemisionController();

  @override
  void dispose() {
    _controller.dispose();
    _instalarController.dispose();
    _especificacionRemisionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TabObrasPage(
      obra: widget.obra,
      controller: _controller,
      instalarController: _instalarController,
      specificationController: _especificacionRemisionController,
    );
  }
}
