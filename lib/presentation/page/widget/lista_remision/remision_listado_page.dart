import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/presentation/utils/build_context_extension.dart';
import 'package:skala/domain/entities/obra.dart';
import 'package:skala/presentation/controller/lista_remision_controller.dart';
import 'package:skala/presentation/page/widget/detalles_remision/detalles_remision_page.dart';
import 'package:skala/presentation/page/widget/lista_remision/remision_item.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/theme/app_text_style.dart';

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
                          child: RemisionItem(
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
