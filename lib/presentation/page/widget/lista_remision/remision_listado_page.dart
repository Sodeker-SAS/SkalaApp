import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/core/build_context_extension.dart';
import 'package:skala/domain/entities/estado_remision.dart';
import 'package:skala/domain/entities/obra.dart';
import 'package:skala/domain/entities/remision.dart';
import 'package:skala/presentation/controller/lista_remision_controller.dart';
import 'package:skala/presentation/page/widget/detalles_remision/detalles_remision_page.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/theme/app_text_style.dart';
import 'package:skala/presentation/utils/estado_color_utils.dart';
import 'package:skala/presentation/utils/estado_remision_ui.dart';
import 'package:skala/presentation/utils/fecha_format_utils.dart';

class RemisionLista extends StatelessWidget {
  const RemisionLista({
    super.key,
    required this.controller,
    required this.obra,
    required this.subtitleGrey,
    required this.onAbrirCalendario,
    required this.topPadding,
    required this.onReturnFromDetail,
  });

  final ListadoRemisionController controller;
  final Obra? obra;
  final Color subtitleGrey;
  final Future<void> Function() onAbrirCalendario;
  final double topPadding;
  final Future<void> Function() onReturnFromDetail;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final remisiones = controller.remisiones;
        final remisionesfiltradas = controller.remisionesFiltradas;
        final queryTrim = controller.buscarremisioncontroller.text.trim();
        final fechaseleccionadaremision = controller.fechaseleccionadaremision;
        final hayFiltroActivo =
            queryTrim.isNotEmpty ||
            fechaseleccionadaremision != null ||
            controller.estadoRemisionSeleccionado != null;
        final safeBottom = MediaQuery.paddingOf(context).bottom;

        if (remisiones == null) {
          // Fix: spinner solo mientras busy; si terminó con error, mostrar mensaje.
          if (controller.busy) {
            return const Center(child: CircularProgressIndicator());
          }
          final error = controller.errorMessage;
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                error ?? 'No se pudieron cargar las remisiones',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: AppFontSizes.body * context.fontScale,
                  color: AppColors.textGrey,
                ),
              ),
            ),
          );
        }

        return Stack(
          children: [
            Opacity(
              opacity: controller.busy ? 0.5 : 1,
              child: CustomScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                slivers: [
                  // Fix: topPadding no movía la lista porque solo vivía en el SliverToBoxAdapter comentado.
                  SliverPadding(padding: EdgeInsets.only(top: topPadding)),

                  // Fix: CustomScrollView exige hijos Sliver; Padding directo provocaba RenderViewport crash.
                  if (remisionesfiltradas.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Text(
                          hayFiltroActivo
                              ? 'No hay resultados'
                              : 'No hay remisiones',
                          style: TextStyle(
                            fontSize: AppFontSizes.body * context.fontScale,
                            color: AppColors.textGrey,
                          ),
                        ),
                      ),
                    )
                  else
                    SliverList(
                      delegate: SliverChildBuilderDelegate((context, index) {
                        final item = remisionesfiltradas[index];
                        return Padding(
                          padding: const EdgeInsets.only(
                            bottom: 10,
                            left: 10,
                            right: 10,
                          ),
                          child: _RemisionItem(
                            remision: item,
                            onTap: () async {
                              FocusManager.instance.primaryFocus?.unfocus();
                              final obraActual = obra;
                              await context.push(
                                '/info_estructura',
                                extra: obraActual != null
                                    ? DetalleRemisionRouteArgs(
                                        remision: item,
                                        obra: obraActual,
                                      )
                                    : item,
                              );
                              if (!context.mounted) return;
                              await onReturnFromDetail();
                            },
                          ),
                        );
                      }, childCount: remisionesfiltradas.length),
                    ),
                  SliverPadding(
                    padding: EdgeInsets.only(bottom: 88 + safeBottom),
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

class _RemisionItem extends StatelessWidget {
  const _RemisionItem({required this.remision, required this.onTap});

  final Remision remision;
  final VoidCallback onTap;

  // Fix: iconos exhaustivos del enum ampliado; recibidoobra sustituye finalizado.
  IconData _iconoEstado(EstadoRemision estado) => switch (estado) {
    EstadoRemision.todos => Icons.construction,
    EstadoRemision.borrador => Icons.edit_note_outlined,
    EstadoRemision.creado => Icons.description_outlined,
    EstadoRemision.despachado => Icons.local_shipping_outlined,
    EstadoRemision.enTransito => Icons.schedule_rounded,
    EstadoRemision.recibidoobra => Icons.check_circle_outline,
    EstadoRemision.anulado => Icons.cancel_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final fontScale = context.fontScale;
    final estado = EstadoRemision.fromString(
      remision.estadoRemision.toString(),
    );
    final color = EstadoColorUtils.colorEstados(estado.code.toString());

    // Fix: franja izquierda con IntrinsicHeight+stretch; double.infinity en Row no tiene altura acotada.
    return Material(
      elevation: 2,
      shadowColor: Colors.black.withValues(alpha: 0.08),
      borderRadius: AppBorderRadius.circular,
      clipBehavior: Clip.antiAlias,
      color: Colors.white,
      child: InkWell(
        onTap: onTap,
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
                          _iconoEstado(estado),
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
                              'Nº ${remision.codigoRemision.toString()}',
                              style: TextStyle(
                                fontSize: AppFontSizes.body * fontScale,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textBlack,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text('Obra: ${remision.nombreObra}'),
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
                                  formatearFechaSinHora(remision.fechaRemision),
                                  style: TextStyle(
                                    fontSize: AppFontSizes.caption * fontScale,
                                    color: AppColors.textGrey,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 100 * fontScale,
                        height: 30,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.1),
                          borderRadius: AppBorderRadius.circular,
                        ),
                        child: Text(
                          estadoRemisionLabel(estado),
                          style: TextStyle(
                            fontSize: AppFontSizes.caption * fontScale,
                            fontWeight: FontWeight.w600,
                            color: color,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.chevron_right_rounded,
                        color: AppColors.secondary,
                        size: 22,
                      ),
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
