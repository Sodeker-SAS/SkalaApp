import 'package:material_ui/material_ui.dart';
import 'package:skala/presentation/controller/especificacion_remision_controller.dart';
import 'package:skala/presentation/controller/piezas_obra_controller.dart';
import 'package:skala/presentation/page/widget/tab_obras/especificacion_instalar_card.dart';
import 'package:skala/presentation/page/widget/tab_obras/pieza_obra_card.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/utils/build_context_extension.dart';

// Fix: listado plano de piezas recibidas en obra (tab Instalar).
class PiezasObraListadoPage extends StatelessWidget {
  const PiezasObraListadoPage({
    super.key,
    required this.controller,
    required this.specificationController,
  });

  final PiezasObraController controller;
  final EspecificacionRemisionController specificationController;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([controller, specificationController]),
      builder: (context, _) {
        final filtered = controller.filteredPieces;
        final specification = specificationController.specification;

        final pieces = controller.pieces;
        if (pieces == null) {
          if (controller.busy) {
            return const Center(child: CircularProgressIndicator());
          }
          return _Message(
            text: controller.errorMessage ?? 'No se pudieron cargar las piezas',
            onRetry: controller.reload,
          );
        }

        return Stack(
          children: [
            Column(
              children: [
                // Fix: card fija (fuera del scroll) con la especificación.
                if (specification != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                    child: EspecificacionInstalarCard(
                      specification: specification,
                      onAfterInstall: _reloadAll,
                    ),
                  ),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: controller.reload,
                    child: CustomScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      slivers: [
                        if (filtered.isEmpty)
                          SliverFillRemaining(
                            hasScrollBody: false,
                            child: _Message(
                              text: controller.hasActiveSearch
                                  ? 'No hay resultados'
                                  : 'No hay piezas recibidas en obra para instalar',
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
                            sliver: SliverList.separated(
                              itemCount: filtered.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (context, index) => PiezaObraCard(
                                piece: filtered[index],
                                onAfterInstall: controller.reload,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            // Fix: sin barra de carga al refrescar (se quitó a pedido).
          ],
        );
      },
    );
  }

  Future<void> _reloadAll() async {
    await Future.wait([controller.reload(), specificationController.reload()]);
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text, this.onRetry});

  final String text;
  final Future<void> Function()? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14 * context.fontScale,
                color: AppColors.textGrey,
              ),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 12),
              TextButton(onPressed: onRetry, child: const Text('Reintentar')),
            ],
          ],
        ),
      ),
    );
  }
}
