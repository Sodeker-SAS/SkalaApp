import 'package:material_ui/material_ui.dart';
import 'package:skala/core/di/instalacion_referencia_composition.dart';
import 'package:skala/presentation/controller/unidades_referencia_controller.dart';
import 'package:skala/presentation/page/widget/instalacion_referencia/unidades_referencia_page.dart';
import 'package:skala/presentation/page/widget/instalacion_referencia/unidades_referencia_route_args.dart';

class UnidadesReferenciaScope extends StatefulWidget {
  const UnidadesReferenciaScope({super.key, required this.args});

  final UnidadesReferenciaRouteArgs args;

  @override
  State<UnidadesReferenciaScope> createState() =>
      _UnidadesReferenciaScopeState();
}

class _UnidadesReferenciaScopeState extends State<UnidadesReferenciaScope> {
  late final UnidadesReferenciaController _controller =
      UnidadesReferenciaController(
        createCargarUnidadesReferencia(),
        createInstalarUnidadesLote(),
        obraCode: widget.args.obraCode,
        contractItemId: widget.args.contractItemId,
        preselectedKey: widget.args.preselectedKey,
      )..load();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      UnidadesReferenciaPage(controller: _controller, args: widget.args);
}
