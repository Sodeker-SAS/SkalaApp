import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/core/build_context_extension.dart';
import 'package:skala/presentation/controller/lista_obras_controller.dart';
import 'package:skala/presentation/page/widget/lista_obras/list_obras_item_page.dart';
import 'package:skala/presentation/theme/app_color.dart';

class ListaObrasListPage extends StatelessWidget {
  const ListaObrasListPage({
    super.key,
    required this.controller,
    required this.topPadding,
  });

  final ListaObrasController controller;
  final double topPadding;

  @override
  Widget build(BuildContext context) {
    final subtitleGrey = AppColors.textGrey;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final obras = controller.obras;
        if (obras == null) {
          // Fix: spinner solo mientras busy; si terminó con error, mostrar mensaje.
          if (controller.busy) {
            return const Center(child: CircularProgressIndicator());
          }
          final error = controller.errorMessage;
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                error ?? 'No se pudieron cargar las obras',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14 * context.fontScale,
                  color: subtitleGrey,
                ),
              ),
            ),
          );
        }

        final filtradas = controller.obrasFiltradas;
        final queryTrim = controller.buscarcontroller.text.trim();
        final hayFiltroActivo =
            queryTrim.isNotEmpty ||
            controller.fechaSeleccionada != null ||
            controller.estadoSeleccionado != null;
        // Fix: sin esto, el último ítem quedaba tapado por la barra de
        // navegación de 3 botones en algunos dispositivos (sin FAB aquí).
        final safeBottom = MediaQuery.paddingOf(context).bottom;

        // Fix: scroll infinito de a 20; al acercarse al final pide otra página al controller.
        return Stack(
          children: [
            Opacity(
              opacity: controller.busy ? 0.5 : 1,
              child: NotificationListener<ScrollNotification>(
                onNotification: (notification) {
                  if (notification.metrics.pixels >=
                      notification.metrics.maxScrollExtent - 240) {
                    controller.loadMore();
                  }
                  return false;
                },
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
                                : 'No hay obras',
                            style: TextStyle(
                              fontSize: 14 * context.fontScale,
                              color: subtitleGrey,
                            ),
                          ),
                        ),
                      )
                    else ...[
                      SliverList(
                        delegate: SliverChildBuilderDelegate((context, index) {
                          final item = filtradas[index];
                          return Padding(
                            padding: const EdgeInsets.only(
                              bottom: 10,
                              left: 10,
                              right: 10,
                            ),
                            child: ListObrasItemPage(
                              obra: item,
                              pendientes: controller.pendientesDe(item),
                              onVisible: () =>
                                  controller.cargarPendientes(item),
                              /*onTap: () {
                                context.push('/submennu_obra', extra: item);
                                FocusManager.instance.primaryFocus?.unfocus();
                              },*/
                              onTap: () =>
                                  context.push('/tab_list_obras', extra: item),
                            ),
                          );
                        }, childCount: filtradas.length),
                      ),
                      if (controller.tieneMasObras)
                        const SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            child: Center(
                              child: SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                    SliverPadding(
                      padding: EdgeInsets.only(bottom: 16 + safeBottom),
                    ),
                  ],
                ),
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
