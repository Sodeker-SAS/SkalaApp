import 'package:material_ui/material_ui.dart';
import 'package:skala/presentation/utils/build_context_extension.dart';
import 'package:skala/presentation/controller/lista_remision_controller.dart';
import 'package:skala/presentation/page/widget/lista_remision/remision_filtro_por_boton_landscape_page.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/theme/app_text_style.dart';
import 'package:skala/presentation/theme/busqueda_input_decoration.dart';

class RemisionSearchCard extends StatelessWidget {
  const RemisionSearchCard({
    super.key,
    required this.controller,
    required this.onAbrirCalendario,
  });

  final ListadoRemisionController controller;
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
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 10, bottom: 5),
              child: Text(
                'Remisiones',
                style: TextStyle(
                  fontSize: AppFontSizes.subtitle * context.fontScale,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textBlack,
                ),
              ),
            ),
            ListenableBuilder(
              listenable: controller,
              builder: (context, _) {
                final queryTrim = controller.buscarremisioncontroller.text
                    .trim();
                final fechaseleccionadaremision =
                    controller.fechaseleccionadaremision;

                if (fechaseleccionadaremision != null) {
                  return Padding(
                    padding: const EdgeInsets.only(
                      left: 10,
                      right: 10,
                      bottom: 8,
                    ),
                    child: TextField(
                      controller: controller.fechaControllerRemision,
                      readOnly: true,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: AppFontSizes.body * context.fontScale,
                      ),
                      decoration: busquedaInputDecoration(
                        context,
                        hintText: 'Seleccionar fecha',
                        prefixIcon: Icon(Icons.event_rounded, size: 22),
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
                    controller: controller.buscarremisioncontroller,
                    decoration: busquedaInputDecoration(
                      context,
                      hintText: 'Buscar remisión',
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
            ListenableBuilder(
              listenable: controller,
              builder: (context, _) => Filtroboton(
                estadoseleccionado: controller.estadoRemisionSeleccionado,
                onEstadosSeleccionados: controller.setEstadosSeleccionados,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
