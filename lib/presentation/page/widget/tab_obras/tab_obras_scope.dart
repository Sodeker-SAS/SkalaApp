import 'package:flutter/material.dart';
import 'package:skala/core/di/app_composition.dart';
import 'package:skala/domain/entities/obra.dart';
import 'package:skala/presentation/controller/lista_remision_controller.dart';
import 'package:skala/presentation/controller/listado_remisiones_obra_controller.dart';
import 'package:skala/presentation/page/widget/tab_obras/tab_obras_page.dart';

// Refactor: auditoría 2026-09-28 (P3-10) — el scope crea y libera los
// controllers; TabObrasPage solo los consume (patrón del resto de scopes).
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

  late final ListadoRemisionesObraController _instalarController =
      createListadoRemisionesObraController();

  @override
  void dispose() {
    _controller.dispose();
    _instalarController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TabObrasPage(
      obra: widget.obra,
      controller: _controller,
      instalarController: _instalarController,
    );
  }
}
