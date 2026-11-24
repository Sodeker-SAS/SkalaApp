import 'package:material_ui/material_ui.dart';
import 'package:skala/presentation/utils/build_context_extension.dart';
import 'package:skala/domain/entities/estado_remision.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_text_style.dart';
import 'package:skala/presentation/utils/estado_color_utils.dart';
import 'package:skala/presentation/utils/estado_remision_ui.dart';

class Filtroboton extends StatefulWidget {
  const Filtroboton({
    super.key,
    required this.estadoseleccionado,
    required this.onEstadosSeleccionados,
  });

  final EstadoRemision? estadoseleccionado;
  final ValueChanged<EstadoRemision?> onEstadosSeleccionados;

  @override
  State<Filtroboton> createState() => _FiltrobotonState();
}

class _FiltrobotonState extends State<Filtroboton> {
  // Fix: chips limitados a los estados que el listado realmente muestra por defecto
  // (despachado/en tránsito); el resto de estados ya no aparece como opción de filtro.
  static const _filtroEstados = [
    EstadoRemision.todos,
    EstadoRemision.creado,
    EstadoRemision.enTransito,
  ];

  bool _estaSeleccionado(EstadoRemision estado) {
    if (estado == EstadoRemision.todos) {
      return widget.estadoseleccionado == null ||
          widget.estadoseleccionado == EstadoRemision.todos;
    }
    return widget.estadoseleccionado == estado;
  }

  void _onTapEstado(EstadoRemision estado) {
    // Fix: TODOS limpia el filtro; antes guardaba código 0 y ocultaba remisiones reales.
    if (estado == EstadoRemision.todos) {
      widget.onEstadosSeleccionados(null);
      return;
    }
    final seleccionado = widget.estadoseleccionado == estado;
    widget.onEstadosSeleccionados(seleccionado ? null : estado);
  }

  // Fix: vertical conserva el diseño original; horizontal usa fila compacta con ancho repartido.
  Widget _buildPortraitFilters(BuildContext context) {
    final scale = context.scale;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SizedBox(
        height: 35 * scale,
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
          scrollDirection: Axis.horizontal,
          itemCount: _filtroEstados.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            final estado = _filtroEstados[index];
            final seleccionado = _estaSeleccionado(estado);
            final color = EstadoColorUtils.colorEstadoRemision(estado);

            return FiltroporBoton(
              text: estadoRemisionLabel(estado),
              color: color,
              seleccionado: seleccionado,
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
                child: RemisionFiltroPorBotonLandscapePage(
                  text: estadoRemisionLabel(_filtroEstados[i]),
                  color: EstadoColorUtils.colorEstadoRemision(
                    _filtroEstados[i],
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

class RemisionFiltroPorBotonLandscapePage extends StatelessWidget {
  const RemisionFiltroPorBotonLandscapePage({
    super.key,
    required this.text,
    required this.color,
    required this.seleccionado,
    required this.height,
    required this.fontSize,
    required this.ontap,
  });

  final String text;
  final Color color;
  final bool seleccionado;
  final double height;
  final double fontSize;
  final VoidCallback ontap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: ontap,
      borderRadius: AppBorderRadius.circular,
      splashColor: color.withValues(alpha: 0.2),
      child: Container(
        width: double.infinity,
        height: height,
        decoration: BoxDecoration(
          color: seleccionado
              ? color.withValues(alpha: 0.12)
              : Color.fromARGB(255, 250, 250, 250),
          borderRadius: AppBorderRadius.circular,
          border: Border.all(
            color: seleccionado ? color : Colors.black.withValues(alpha: 0.1),
            width: seleccionado ? 1.5 : 1,
          ),
        ),
        child: Center(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: seleccionado ? color : Colors.black,
              fontSize: fontSize,
            ),
          ),
        ),
      ),
    );
  }
}

class FiltroporBoton extends StatelessWidget {
  final String text;
  final Color color;
  final bool seleccionado;
  final bool textseleccionado;
  final VoidCallback ontap;

  const FiltroporBoton({
    super.key,
    required this.text,
    required this.color,
    required this.seleccionado,
    required this.textseleccionado,
    required this.ontap,
  });

  @override
  Widget build(BuildContext context) {
    final scale = context.scale;
    final fontScale = context.fontScale;
    return InkWell(
      onTap: ontap,
      borderRadius: AppBorderRadius.circular,
      splashColor: color.withValues(alpha: 0.2),
      child: Container(
        width: 100 * scale,
        height: 50 * scale,
        decoration: BoxDecoration(
          color: seleccionado
              ? color.withValues(alpha: 0.12)
              : Color.fromARGB(255, 250, 250, 250),
          borderRadius: AppBorderRadius.circular,
          border: Border.all(
            color: seleccionado ? color : Colors.black.withValues(alpha: 0.1),
            width: seleccionado ? 1.5 : 1,
          ),
        ),
        child: Center(
          child: Text(
            text,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: seleccionado
                  ? (textseleccionado ? Colors.black : color)
                  : Colors.black,
              fontSize: AppFontSizes.caption * fontScale,
            ),
          ),
        ),
      ),
    );
  }
}
