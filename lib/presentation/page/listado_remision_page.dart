import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/core/build_context_extension.dart';
import 'package:skala/presentation/controller/lista_remision_controller.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/theme/busqueda_input_decoration.dart';

class ListadoRemisionPage extends StatefulWidget {
  const ListadoRemisionPage({super.key, required this.controller});

  final ListadoRemisionController controller;

  @override
  State<ListadoRemisionPage> createState() => _ListadoRemisionPageState();
}

class _ListadoRemisionPageState extends State<ListadoRemisionPage> {
  ListadoRemisionController get _controller => widget.controller;
  final _borderGrey = Color(0xFFD9D9D9);
  final _subtitleGrey = AppColors.text2;
  @override
  void initState() {
    super.initState();
    _controller.cargarRemisiones();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.text3,
        title: Text('Listado de Remisiones'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          ListenableBuilder(
            listenable: _controller,
            builder: (context, _) {
              final queryTrim = _controller.buscarremisioncontroller.text
                  .trim();
              final fechaseleccionadaremision =
                  _controller.fechaseleccionadaremision;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsetsGeometry.fromLTRB(16, 14, 16, 10),
                    child: fechaseleccionadaremision != null
                        ? TextField(
                            controller: _controller.fechaControllerRemision,
                            readOnly: true,
                            style: TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                              fontSize: 14 * context.fontScale,
                            ),
                            decoration: busquedaInputDecoration(
                              context,
                              hintText: 'Seleccionar fecha',
                              prefixIcon: Icon(
                                Icons.calendar_month,
                                color: AppColors.text2,
                              ),
                              suffixIcon: IconButton(
                                onPressed: () {
                                  _controller.fechaseleccionadaremision = null;
                                  _controller.fechaControllerRemision.clear();
                                },
                                icon: Icon(Icons.close, color: AppColors.text2),
                              ),
                            ),
                          )
                        : TextField(
                            controller: _controller.buscarremisioncontroller,
                            decoration: busquedaInputDecoration(
                              context,
                              hintText: 'Buscar remisión',
                              prefixIcon: Icon(
                                Icons.search,
                                color: _subtitleGrey,
                              ),
                              suffixIcon: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (queryTrim.isNotEmpty)
                                    IconButton(
                                      onPressed: () {},
                                      icon: Icon(Icons.clear),
                                    ),
                                  IconButton(
                                    onPressed: () {},
                                    icon: Icon(Icons.calendar_month),
                                  ),
                                ],
                              ),
                            ),
                          ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
      floatingActionButton: SizedBox(
        width: 70,
        height: 70,
        child: IconButton(
          style: IconButton.styleFrom(
            backgroundColor: AppColors.secondary,
            shape: CircleBorder(),
          ),
          onPressed: () async {
            final code = await context.push<String>('/scaner');
            if (code != null) {}
          },
          icon: Icon(Icons.qr_code_scanner, size: 30, color: AppColors.text3),
        ),
      ),
    );
  }
}

class _RemisionLista extends StatelessWidget {
  final ListadoRemisionController controller;

  const _RemisionLista({required this.controller});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final remisiones = controller.remisiones;

        if (remisiones == null) {
          return const Center(child: CircularProgressIndicator());
        }

        return Stack();
      },
    );
  }
}
