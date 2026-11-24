import 'package:material_ui/material_ui.dart';
import 'package:skala/presentation/controller/detalles_remision_detalles_controller.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/theme/busqueda_input_decoration.dart';

// Fix: buscador del tab Detalles en archivo propio; la page solo lo coloca y filtra.
class DetallesBusquedaArticulosPage extends StatelessWidget {
  const DetallesBusquedaArticulosPage({
    super.key,
    required this.detallesController,
  });

  final DetallesRemisionDetallesController detallesController;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: detallesController,
      builder: (context, _) {
        final queryTrim = detallesController.searchController.text.trim();

        // Fix: padding compacto; el campo vive dentro de la tarjeta del TabBar.
        return Padding(
          padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
          child: TextField(
            controller: detallesController.searchController,
            textInputAction: TextInputAction.search,
            decoration: busquedaInputDecoration(
              context,
              hintText: 'Buscar artículo (OP o descripción)...',
              prefixIcon: Icon(
                Icons.search_rounded,
                color: AppColors.textGrey,
                size: 22,
              ),
              suffixIcon: queryTrim.isNotEmpty
                  ? IconButton(
                      onPressed: () {
                        detallesController.clearSearch();
                        FocusManager.instance.primaryFocus?.unfocus();
                      },
                      icon: const Icon(Icons.close_rounded),
                    )
                  : null,
            ),
          ),
        );
      },
    );
  }
}
