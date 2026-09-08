import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/core/build_context_extension.dart';
import 'package:skala/presentation/controller/listado_estructura_controller.dart';
import 'package:skala/presentation/page/widget/listado_estructura/estructura_listado_item_page.dart';
import 'package:skala/presentation/theme/app_color.dart';

class EstructuraListadosPage extends StatelessWidget {
  const EstructuraListadosPage({
    super.key,
    required this.controller,
    required this.topPadding,
  });

  final ListadoEstructurasController controller;
  final double topPadding;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final estructuras = controller.estructuras;
        if (estructuras == null) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.errorMessage != null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                controller.errorMessage!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14 * context.fontScale,
                  color: AppColors.textGrey,
                ),
              ),
            ),
          );
        }

        final filtradas = controller.estructurasFiltradas;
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
                              : 'No hay estructuras',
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
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: EstructuraListadoItemPage(
                              estructura: filtradas[index],
                              onTap: () async {
                                await context.push(
                                  '/instalar',
                                  extra: filtradas[index],
                                );
                                if (!context.mounted) return;
                                await controller.cargarEstructuras();
                              },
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
