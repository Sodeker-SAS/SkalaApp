import 'package:material_ui/material_ui.dart';
import 'package:skala/presentation/utils/build_context_extension.dart';
import 'package:skala/domain/entities/estado_obra.dart';
import 'package:skala/presentation/page/widget/lista_obras/lista_filtrado_por_boton_land_scope_page.dart';
import 'package:skala/presentation/page/widget/lista_obras/lista_filtro_por_boton_page.dart';
import 'package:skala/presentation/theme/app_text_style.dart';
import 'package:skala/presentation/utils/estado_color_utils.dart';
import 'package:skala/presentation/utils/estado_obra_iu.dart';

/// Fix: filtro de estados de obra (EstadoObra); no reutilizar el de remisiones.
class Filtroboton extends StatefulWidget {
  const Filtroboton({
    super.key,
    required this.estadoseleccionado,
    required this.onEstadosSeleccionados,
  });

  final EstadoObra? estadoseleccionado;
  final ValueChanged<EstadoObra?> onEstadosSeleccionados;

  @override
  State<Filtroboton> createState() => _FiltrobotonState();
}

class _FiltrobotonState extends State<Filtroboton> {
  // Primero los que más se usan (en ejecución y finalizadas) y TODAS al
  // final; sin filtro activo equivale a TODAS.
  static const _filtroEstados = [
    EstadoObra.radicado,
    EstadoObra.finalizado,
    EstadoObra.creado,
    EstadoObra.anulado,
    EstadoObra.todos,
  ];

  bool _estaSeleccionado(EstadoObra estado) {
    if (estado == EstadoObra.todos) {
      return widget.estadoseleccionado == null;
    }
    return widget.estadoseleccionado == estado;
  }

  void _onTapEstado(EstadoObra estado) {
    // Fix: TODAS limpia el filtro; no usar código 0 en el controller.
    if (estado == EstadoObra.todos) {
      widget.onEstadosSeleccionados(null);
      return;
    }
    final seleccionado = widget.estadoseleccionado == estado;
    widget.onEstadosSeleccionados(seleccionado ? null : estado);
  }

  // Fix: con chips, scroll horizontal evita overflow en pantallas estrechas.
  Widget _buildPortraitFilters(BuildContext context) {
    final scale = context.scale;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SizedBox(
        height: 35 * scale,
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          scrollDirection: Axis.horizontal,
          itemCount: _filtroEstados.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            final estado = _filtroEstados[index];
            return ListaFiltroPorBotonPage(
              text: estadoObraLabel(estado),
              color: EstadoObraColorUtils.colorEstadosObra(
                estado.code.toString(),
              ),
              seleccionado: _estaSeleccionado(estado),
              textseleccionado: false,
              ontap: () => _onTapEstado(estado),
            );
          },
        ),
      ),
    );
  }

  Widget _buildLandscapeFilters(BuildContext context) {
    final buttonHeight = 40.0 * context.fontScale;
    final buttonFontSize = AppFontSizes.caption * context.fontScale;

    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 6),
      child: SizedBox(
        height: buttonHeight,
        child: Row(
          children: [
            for (var i = 0; i < _filtroEstados.length; i++) ...[
              if (i > 0) const SizedBox(width: 6),
              Expanded(
                child: ListaFiltradoPorBotonLandScopePage(
                  text: estadoObraLabel(_filtroEstados[i]),
                  color: EstadoObraColorUtils.colorEstadosObra(
                    _filtroEstados[i].code.toString(),
                  ),
                  seleccionado: _estaSeleccionado(_filtroEstados[i]),
                  height: buttonHeight,
                  fontSize: buttonFontSize,
                  ontap: () => _onTapEstado(_filtroEstados[i]),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLandscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;

    return isLandscape
        ? _buildLandscapeFilters(context)
        : _buildPortraitFilters(context);
  }
}
