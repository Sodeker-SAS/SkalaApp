import 'package:flutter/material.dart';
import 'package:skala/core/build_context_extension.dart';
import 'package:skala/domain/entities/estado_obra.dart';
import 'package:skala/domain/entities/obra.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/theme/app_text_style.dart';
import 'package:skala/presentation/utils/estado_color_utils.dart';
import 'package:skala/presentation/utils/estado_obra_iu.dart';
import 'package:skala/presentation/utils/fecha_format_utils.dart';

class ListObrasItemPage extends StatefulWidget {
  const ListObrasItemPage({
    super.key,
    required this.obra,
    required this.onTap,
    this.pendientes,
    this.onVisible,
  });

  final Obra obra;
  final VoidCallback onTap;
  // Fix: null = aún no se consultó; el conteo se pide una sola vez al hacerse visible.
  final int? pendientes;
  final VoidCallback? onVisible;

  @override
  State<ListObrasItemPage> createState() => _ListObrasItemPageState();
}

class _ListObrasItemPageState extends State<ListObrasItemPage> {
  @override
  void initState() {
    super.initState();
    widget.onVisible?.call();
  }

  IconData _iconEstadoObra(EstadoObra estado) => switch (estado) {
    EstadoObra.todos => Icons.apps_rounded,
    EstadoObra.creado => Icons.construction,
    EstadoObra.radicado => Icons.construction,
    EstadoObra.finalizado => Icons.check_circle,
    EstadoObra.anulado => Icons.cancel,
  };

  @override
  Widget build(BuildContext context) {
    final obra = widget.obra;
    final pendientes = widget.pendientes;
    final fontScale = context.fontScale;
    final estadoObra = EstadoObra.fromString(obra.estado.toString());
    final color = EstadoObraColorUtils.colorEstadosObra(
      estadoObra.code.toString(),
    );
    // Fix: Row+stretch en SliverList recibe altura infinita; IntrinsicHeight acota la franja izquierda.
    return Material(
      shadowColor: Colors.black.withValues(alpha: 0.08),
      elevation: 2,
      borderRadius: AppBorderRadius.circular,
      clipBehavior: Clip.antiAlias,
      color: Colors.white,
      child: InkWell(
        onTap: widget.onTap,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                width: 4,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: const BorderRadius.only(
                    topLeft: AppBorderRadius.radius,
                    bottomLeft: AppBorderRadius.radius,
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 14,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _iconEstadoObra(estadoObra),
                          color: color,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              obra.nombreobra,
                              style: TextStyle(
                                fontSize: AppFontSizes.subtitle * fontScale,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textBlack,
                              ),
                            ),
                            Text(
                              obra.direccion,
                              style: TextStyle(
                                fontSize: AppFontSizes.caption * fontScale,
                                color: AppColors.textGrey,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(
                                  Icons.calendar_today_outlined,
                                  size: 14,
                                  color: AppColors.textGrey,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  formatearFechaSinHora(obra.fechaCreacion),
                                  style: TextStyle(
                                    fontSize: AppFontSizes.caption * fontScale,
                                    color: AppColors.textGrey,
                                  ),
                                ),
                              ],
                            ),
                            if (pendientes != null && pendientes > 0) ...[
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(
                                    Icons.inventory_2_outlined,
                                    size: 14,
                                    color: AppColors.warning,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '$pendientes por recibir',
                                    style: TextStyle(
                                      fontSize:
                                          AppFontSizes.caption * fontScale,
                                      color: AppColors.warning,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                      Container(
                        width: 120,
                        height: 30,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.1),
                          borderRadius: AppBorderRadius.circular,
                        ),
                        child: Text(
                          estadoObraLabel(estadoObra),
                          style: TextStyle(
                            fontSize: AppFontSizes.caption * fontScale,
                            fontWeight: FontWeight.w600,
                            color: color,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(Icons.chevron_right_rounded, size: 30, color: color),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
