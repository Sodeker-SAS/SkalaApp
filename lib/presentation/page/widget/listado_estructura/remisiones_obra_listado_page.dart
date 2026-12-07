import 'package:material_ui/material_ui.dart';
import 'package:skala/presentation/utils/build_context_extension.dart';
import 'package:skala/domain/entities/detalles_remision/detalles_remision_detalles.dart';
import 'package:skala/domain/entities/remision.dart';
import 'package:skala/presentation/controller/listado_remisiones_obra_controller.dart';
import 'package:skala/presentation/page/widget/listado_estructura/detalle_op_inline_list.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/utils/fecha_format_utils.dart';

// Fix: sliver list de remisiones de la obra; cada card expande sus OPs inline.
class RemisionesObraListadoPage extends StatelessWidget {
  const RemisionesObraListadoPage({
    super.key,
    required this.controller,
    required this.topPadding,
  });

  final ListadoRemisionesObraController controller;
  final double topPadding;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final remisiones = controller.remisiones;
        if (remisiones == null) {
          if (controller.busy) {
            return const Center(child: CircularProgressIndicator());
          }
          return Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                controller.errorMessage ??
                    'No se pudieron cargar las remisiones',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14 * context.fontScale,
                  color: AppColors.textGrey,
                ),
              ),
            ),
          );
        }

        final filtradas = controller.remisionesFiltradas;
        final hayFiltroActivo = controller.hayFiltroActivo;

        return Stack(
          children: [
            Opacity(
              opacity: controller.busy ? 0.5 : 1,
              child: CustomScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                slivers: [
                  SliverPadding(padding: EdgeInsets.only(top: topPadding)),
                  if (filtradas.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Text(
                          hayFiltroActivo
                              ? 'No hay resultados'
                              : 'No hay remisiones',
                          style: TextStyle(
                            fontSize: 14 * context.fontScale,
                            color: AppColors.textGrey,
                          ),
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(
                        10,
                        0,
                        10,
                        5 + MediaQuery.paddingOf(context).bottom,
                      ),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate((context, index) {
                          final item = filtradas[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _RemisionObraCard(
                              remision: item,
                              expandida:
                                  controller.remisionExpandidaCodigo ==
                                  item.codigoRemision,
                              onTap: () => controller.toggleExpandir(item),
                              detallesFuture: controller.detallesFuture(
                                item.codigoRemision,
                              ),
                              filterDetalles:
                                  controller.filtrarDetallesPorAvance,
                              onAfterInstalar: () => controller
                                  .refrescarDetalles(item.codigoRemision),
                            ),
                          );
                        }, childCount: filtradas.length),
                      ),
                    ),
                ],
              ),
            ),
            if (controller.busy)
              const Align(
                alignment: Alignment.topCenter,
                child: LinearProgressIndicator(minHeight: 2),
              ),
          ],
        );
      },
    );
  }
}

// Fix: se quita badge/strip/icono de estado de remisión; en Instalar no aporta.
class _RemisionObraCard extends StatelessWidget {
  const _RemisionObraCard({
    required this.remision,
    required this.expandida,
    required this.onTap,
    required this.detallesFuture,
    required this.filterDetalles,
    required this.onAfterInstalar,
  });

  final Remision remision;
  final bool expandida;
  final VoidCallback onTap;
  final Future<List<DetallesRemisionDetalles>>? detallesFuture;
  final List<DetallesRemisionDetalles> Function(List<DetallesRemisionDetalles>)
  filterDetalles;
  final Future<void> Function() onAfterInstalar;

  @override
  Widget build(BuildContext context) {
    final fontScale = context.fontScale;
    final accent = AppColors.primary;

    return Material(
      elevation: 2,
      shadowColor: Colors.black.withValues(alpha: 0.08),
      borderRadius: AppBorderRadius.circular,
      clipBehavior: Clip.antiAlias,
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: onTap,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    width: 4,
                    decoration: BoxDecoration(
                      color: accent,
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
                              color: accent.withValues(alpha: 0.12),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.description_outlined,
                              color: accent,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Nº ${remision.codigoRemision}',
                                  style: TextStyle(
                                    fontSize: 14 * fontScale,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textBlack,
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
                                      formatearFechaSinHora(
                                        remision.fechaRemision,
                                      ),
                                      style: TextStyle(
                                        fontSize: 12 * fontScale,
                                        color: AppColors.textGrey,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          AnimatedRotation(
                            turns: expandida ? 0.25 : 0,
                            duration: const Duration(milliseconds: 150),
                            child: Icon(
                              Icons.chevron_right_rounded,
                              color: AppColors.secondary,
                              size: 22,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (expandida)
            DetalleOpInlineList(
              future: detallesFuture,
              filterDetalles: filterDetalles,
              onAfterInstalar: onAfterInstalar,
            ),
        ],
      ),
    );
  }
}
