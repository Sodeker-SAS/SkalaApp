import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/core/build_context_extension.dart';
import 'package:skala/domian/model/estado_remision.dart';
import 'package:skala/presentation/controller/lista_obras_controller.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/utils/estado_color_utils.dart';

// Colores alineados con la referencia visual de la pantalla de listado.
final _actionGreen = AppColors.secondary;
final _borderGrey = Color(0xFFD9D9D9);
final _subtitleGrey = AppColors.text2;

class ListaObrasPage extends StatefulWidget {
  const ListaObrasPage({super.key});

  @override
  State<ListaObrasPage> createState() => _ListaObrasPageState();
}

class _ListaObrasPageState extends State<ListaObrasPage> {
  final _controller = ListaObrasController();

  @override
  void initState() {
    super.initState();
    _controller.cargarObras();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.text3,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'Listado de obras',
          style: TextStyle(
            fontSize: 18 * context.fontScale,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      body: Column(
        children: [
          ListenableBuilder(
            listenable: _controller.buscarcontroller,
            builder: (context, _) {
              final queryTrim = _controller.buscarcontroller.text.trim();
              return Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                child: TextField(
                  controller: _controller.buscarcontroller,
                  decoration: InputDecoration(
                    hintText: 'Buscar obra',
                    hintStyle: TextStyle(
                      color: _subtitleGrey,
                      fontSize: 14 * context.fontScale,
                    ),
                    prefixIcon: Icon(Icons.search, color: _subtitleGrey),
                    suffixIcon: queryTrim.isNotEmpty
                        ? IconButton(
                            icon: Icon(Icons.clear, color: _subtitleGrey),
                            onPressed: () {
                              _controller.clearSearch();
                              FocusManager.instance.primaryFocus?.unfocus();
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: _borderGrey),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: _borderGrey),
                    ),
                  ),
                ),
              );
            },
          ),

          Expanded(child: _ObrasLista(controller: _controller)),
        ],
      ),
    );
  }
}

class _ObrasLista extends StatelessWidget {
  final ListaObrasController controller;

  const _ObrasLista({required this.controller});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final obras = controller.obras;
        if (obras == null) {
          return const Center(child: CircularProgressIndicator());
        }

        final filtradas = controller.obrasFiltradas;
        final busqueda = controller.buscarcontroller.text.trim();

        Widget content;
        if (filtradas.isEmpty) {
          content = Center(
            child: Text(
              busqueda.isEmpty ? 'No hay obras' : 'No hay resultados',
              style: TextStyle(
                fontSize: 14 * context.fontScale,
                color: _subtitleGrey,
              ),
            ),
          );
        } else {
          final safeBottom = MediaQuery.paddingOf(context).bottom;

          content = RepaintBoundary(
            child: ListView.separated(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.only(bottom: 88 + safeBottom),
              itemCount: filtradas.length,
              separatorBuilder: (_, _) => Divider(
                height: 1,
                thickness: 1,
                color: _borderGrey,
                indent: 16,
                endIndent: 16,
              ),
              itemBuilder: (context, index) {
                final item = filtradas[index];
                return InkWell(
                  onTap: () {
                    context.push('/submennu_obra');
                    FocusManager.instance.primaryFocus?.unfocus();
                  },
                  child: _ObrasItem(obra: item),
                );
              },
            ),
          );
        }

        return Stack(
          children: [
            Opacity(opacity: controller.busy ? 0.5 : 1, child: content),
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

class _ObrasItem extends StatelessWidget {
  final Obra obra;

  const _ObrasItem({required this.obra});

  @override
  Widget build(BuildContext context) {
    final fontScale = context.fontScale;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  obra.obra.toUpperCase(),
                  style: TextStyle(
                    fontSize: 14 * fontScale,
                    fontWeight: FontWeight.bold,
                    color: AppColors.text1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  obra.direccion.toUpperCase(),
                  style: TextStyle(
                    fontSize: 13 * fontScale,
                    fontWeight: FontWeight.bold,
                    color: _subtitleGrey,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'REM: ${obra.referencia}',
                  style: TextStyle(
                    fontSize: 12 * fontScale,
                    color: _subtitleGrey,
                    height: 1.2,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                /*Container(
                  width: 120,
                  padding: EdgeInsets.all(0),
                  decoration: BoxDecoration(
                    color: EstadoColorUtils.colorEstados(
                      obra.estado.toString(),
                    ).withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(
                      color: EstadoColorUtils.colorEstados(
                        obra.estado.toString(),
                      ),
                    ),
                  ),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(
                        EstadoRemision.fromString(
                          obra.estado.toString(),
                        ).labelUi,
                        style: TextStyle(
                          fontSize: 12 * fontScale,
                          fontWeight: FontWeight.bold,
                          color: EstadoColorUtils.colorEstados(
                            obra.estado.toString(),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),*/
              ],
            ),
          ),
          const SizedBox(width: 8),

          SizedBox(
            width: 120,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Expanded(
                      child: Container(
                        padding: EdgeInsets.all(0),
                        decoration: BoxDecoration(
                          color: EstadoColorUtils.colorEstados(
                            obra.estado.toString(),
                          ).withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(5),
                          border: Border.all(
                            color: EstadoColorUtils.colorEstados(
                              obra.estado.toString(),
                            ),
                          ),
                        ),
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Text(
                              EstadoRemision.fromString(
                                obra.estado.toString(),
                              ).labelUi,
                              style: TextStyle(
                                fontSize: 12 * fontScale,
                                fontWeight: FontWeight.bold,
                                color: EstadoColorUtils.colorEstados(
                                  obra.estado.toString(),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Material(
                  color: _actionGreen,
                  shape: const CircleBorder(),
                  clipBehavior: Clip.antiAlias,
                  child: SizedBox(
                    width: 36,
                    height: 36,
                    child: Icon(
                      Icons.chevron_right,
                      color: Colors.white,
                      size: 22 * fontScale,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
