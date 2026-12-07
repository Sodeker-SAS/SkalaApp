import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/core/di/app_composition.dart';
import 'package:skala/domain/entities/obra.dart';
import 'package:skala/presentation/controller/listado_remisiones_obra_controller.dart';
import 'package:skala/presentation/page/widget/listado_estructura/estructura_filtro_avance_boton_page.dart';
import 'package:skala/presentation/page/widget/listado_estructura/remisiones_obra_listado_page.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/theme/busqueda_input_decoration.dart';
import 'package:skala/presentation/widgets/remision_header.dart';

// Fix: padding bajo búsqueda + chips de avance (TODOS/Bajo/Medio).
const _listadoEstructurasTopPadding = 120.0;

// Fix: Instalar lista remisiones de la obra; filtro por avance, no por estado.
class ListadoEstructurasScope extends StatefulWidget {
  const ListadoEstructurasScope({super.key, required this.obra});

  final Obra obra;

  @override
  State<ListadoEstructurasScope> createState() =>
      _ListadoEstructurasScopeState();
}

class _ListadoEstructurasScopeState extends State<ListadoEstructurasScope> {
  late final ListadoRemisionesObraController _controller =
      createListadoRemisionesObraController();

  @override
  void initState() {
    super.initState();
    _controller.cargarRemisiones(consecutivoObra: widget.obra.referencia);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListadoEstructuras(controller: _controller);
  }
}

class ListadoEstructuras extends StatefulWidget {
  const ListadoEstructuras({super.key, required this.controller});
  final ListadoRemisionesObraController controller;

  @override
  State<ListadoEstructuras> createState() => _ListadoEstructurasState();
}

class _ListadoEstructurasState extends State<ListadoEstructuras> {
  ListadoRemisionesObraController get _controller => widget.controller;

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final headerTotal = topInset + remisionHeaderHeight;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        // Fix: en iOS describe el fondo; dark → hora/batería en blanco.
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.remisionBodyBackground,
        body: Stack(
          clipBehavior: Clip.none,
          children: [
            Column(
              children: [
                RemisionHeader(
                  height: headerTotal,
                  onBack: () => context.pop(),
                  title: 'LISTADO DE\nREMISIONES',
                  compactTypography: true,
                ),
                Expanded(
                  child: RemisionesObraListadoPage(
                    controller: _controller,
                    topPadding: _listadoEstructurasTopPadding,
                  ),
                ),
              ],
            ),
            Positioned(
              top: headerTotal - remisionSearchCardOverlap,
              left: 10,
              right: 10,
              child: _EstructurasSearchCard(controller: _controller),
            ),
          ],
        ),
      ),
    );
  }
}

// Fix: búsqueda + FiltroAvanceBoton (TODOS/Bajo/Medio); sin chips de estado.
class _EstructurasSearchCard extends StatelessWidget {
  const _EstructurasSearchCard({required this.controller});

  final ListadoRemisionesObraController controller;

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
            ListenableBuilder(
              listenable: controller,
              builder: (context, _) {
                final queryTrim = controller.buscarController.text.trim();
                return Padding(
                  padding: const EdgeInsets.only(
                    left: 10,
                    right: 10,
                    bottom: 8,
                  ),
                  child: TextField(
                    controller: controller.buscarController,
                    decoration: busquedaInputDecoration(
                      context,
                      hintText: 'Buscar remisión...',
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        color: AppColors.textGrey,
                        size: 22,
                      ),
                      suffixIcon: queryTrim.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                controller.clearSearch();
                                FocusManager.instance.primaryFocus?.unfocus();
                              },
                              icon: const Icon(Icons.close_rounded),
                            )
                          : null,
                    ),
                  ),
                );
              },
            ),
            ListenableBuilder(
              listenable: controller,
              builder: (context, _) => FiltroAvanceBoton(
                avanceSeleccionado: controller.filtroAvance,
                onAvanceSeleccionado: controller.setFiltroAvance,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
