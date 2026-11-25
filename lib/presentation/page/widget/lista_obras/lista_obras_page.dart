import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/core/di/app_composition.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/presentation/controller/lista_obras_controller.dart';
import 'package:skala/presentation/page/widget/lista_obras/lista_obras_list_page.dart';
import 'package:skala/presentation/page/widget/lista_obras/lista_remision_card_page.dart';
import 'package:skala/presentation/widgets/fecha_qx_picker.dart';
import 'package:skala/presentation/widgets/remision_header.dart';

// Fix: padding superior del listado bajo la tarjeta de búsqueda; ajustar solo en esta pantalla.
//const _listaObrasTopPadding = 120.0;

// Refactor: scope en el mismo archivo; la ruta crea/dispose el controller, la page solo lo consume.
class ListaObrasScope extends StatefulWidget {
  const ListaObrasScope({super.key});

  @override
  State<ListaObrasScope> createState() => _ListaObrasScopeState();
}

class _ListaObrasScopeState extends State<ListaObrasScope> {
  late final ListaObrasController _controller = createListaObrasController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListaObrasPage(controller: _controller);
  }
}

// Fix: gris de subtítulos alineado con lista_remision_page.

class ListaObrasPage extends StatefulWidget {
  const ListaObrasPage({super.key, required this.controller});

  final ListaObrasController controller;

  @override
  State<ListaObrasPage> createState() => _ListaObrasPageState();
}

class _ListaObrasPageState extends State<ListaObrasPage> {
  ListaObrasController get _controller => widget.controller;
  @override
  void initState() {
    super.initState();
    _controller.cargarObras();
  }

  // Refactor: Fecha Qx vía showFechaQxPicker; la page solo aplica filtro y log.
  Future<void> _abrirCalendario(BuildContext context) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final fecha = await showFechaQxPicker(
      context,
      initialDate: _controller.fechaSeleccionada ?? DateTime.now(),
    );
    if (fecha != null) {
      _controller.setFechaSeleccionada(fecha);
      AppLogger.instance.info('Fecha seleccionada: $fecha');
    }
  }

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
        // Fix: sin fondo gris las tarjetas no contrastan como en lista_remision_page.
        backgroundColor: remisionBodyBackground,
        body: Stack(
          clipBehavior: Clip.none,
          children: [
            Column(
              children: [
                RemisionHeader(
                  height: headerTotal,
                  onBack: () => context.pop(),
                  title: 'Obras',
                ),
                Expanded(
                  child: ListaObrasListPage(
                    controller: _controller,
                    // Fix: la lista debe empezar bajo la tarjeta de búsqueda flotante, no bajo el status bar.
                    //topPadding: _listaObrasTopPadding,
                    topPadding: 70,
                  ),
                ),
              ],
            ),
            Positioned(
              top: headerTotal - remisionSearchCardOverlap,
              left: 10,
              right: 10,
              child: ListaRemisionCardPage(
                controller: _controller,
                onAbrirCalendario: () => _abrirCalendario(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
