import 'package:material_ui/material_ui.dart';
import 'package:skala/presentation/utils/build_context_extension.dart';
import 'package:skala/presentation/controller/lista_obras_controller.dart';
import 'package:skala/presentation/page/widget/lista_obras/lista_filtro_boton_page.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/theme/app_text_style.dart';
import 'package:skala/presentation/theme/busqueda_input_decoration.dart';

class ListaRemisionCardPage extends StatelessWidget {
  const ListaRemisionCardPage({
    super.key,
    required this.controller,
    required this.onAbrirCalendario,
  });

  final ListaObrasController controller;
  final Future<void> Function() onAbrirCalendario;

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 6,
      shadowColor: AppColors.primary.withValues(alpha: 0.15),
      borderRadius: AppBorderRadius.circular,
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 12, 10, 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListenableBuilder(
              listenable: controller,
              builder: (context, _) {
                final queryTrim = controller.buscarcontroller.text.trim();
                final fechaseleccionadaobra = controller.fechaSeleccionada;

                if (fechaseleccionadaobra != null) {
                  return Padding(
                    padding: const EdgeInsets.only(
                      left: 10,
                      right: 10,
                      bottom: 8,
                    ),
                    child: TextField(
                      controller: controller.fechaController,
                      readOnly: true,
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                        fontSize: AppFontSizes.body * context.fontScale,
                      ),
                      decoration: busquedaInputDecoration(
                        context,
                        hintText: 'Seleccionar fecha',
                        prefixIcon: Icon(
                          Icons.event_rounded,
                          color: AppColors.primary,
                          size: 20,
                        ),
                        suffixIcon: IconButton(
                          onPressed: controller.clearFechaSeleccionada,
                          icon: Icon(
                            Icons.close_rounded,
                            color: AppColors.textGrey,
                          ),
                        ),
                      ),
                    ),
                  );
                }

                return Padding(
                  padding: const EdgeInsets.only(
                    left: 10,
                    right: 10,
                    bottom: 8,
                  ),
                  child: TextField(
                    controller: controller.buscarcontroller,
                    decoration: busquedaInputDecoration(
                      context,
                      hintText: 'Buscar obra',
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        color: AppColors.textGrey,
                        size: 22,
                      ),
                      suffixIcon: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (queryTrim.isNotEmpty)
                            IconButton(
                              onPressed: () {
                                controller.clearSearch();
                                FocusManager.instance.primaryFocus?.unfocus();
                              },
                              icon: const Icon(Icons.close_rounded),
                            ),
                          IconButton(
                            onPressed: onAbrirCalendario,
                            icon: Icon(
                              Icons.calendar_month_rounded,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
            // Fix: botones de filtro por estado ocultos a pedido; se conservan
            // en el árbol (sin borrar) por si se reactivan más adelante.
            Visibility(
              visible: false,
              maintainState: true,
              child: ListenableBuilder(
                listenable: controller,
                // Fix: Filtroboton de obras (EstadoObra), no el de remisiones.
                builder: (context, _) => Filtroboton(
                  estadoseleccionado: controller.estadoSeleccionado,
                  onEstadosSeleccionados: controller.setEstadosSeleccionados,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
