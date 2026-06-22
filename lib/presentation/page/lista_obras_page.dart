import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/core/build_context_extension.dart';
import 'package:skala/core/di/app_composition.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domian/entities/obra.dart';
import 'package:skala/domian/entities/estado_remision.dart';
import 'package:skala/presentation/controller/lista_obras_controller.dart';
import 'package:skala/presentation/widgets/fecha_qx_picker.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/utils/estado_color_utils.dart';
import 'package:skala/presentation/utils/estado_remision_ui.dart';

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

// Colores alineados con la referencia visual de la pantalla de listado.
final _actionGreen = AppColors.secondary;
final _borderGrey = Color(0xFFD9D9D9);
final _subtitleGrey = AppColors.text2;

InputDecoration _busquedaDecoration(
  BuildContext context, {
  String? hintText,
  Widget? prefixIcon,
  Widget? suffixIcon,
}) {
  return InputDecoration(
    hintText: hintText,
    hintStyle: TextStyle(
      color: _subtitleGrey,
      fontSize: 14 * context.fontScale,
    ),
    prefixIcon: prefixIcon,
    suffixIcon: suffixIcon,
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
  );
}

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
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.text3,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'Obras',
          style: TextStyle(
            fontSize: 18 * context.fontScale,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      body: Column(
        children: [
          ListenableBuilder(
            listenable: _controller,
            builder: (context, _) {
              final queryTrim = _controller.buscarcontroller.text.trim();
              final fechaSeleccionada = _controller.fechaSeleccionada;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                    child: fechaSeleccionada != null
                        ? TextField(
                            // Fix: con fecha activa el campo muestra el texto y la X reemplaza al calendario.
                            controller: _controller.fechaController,
                            readOnly: true,
                            style: TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                              fontSize: 14 * context.fontScale,
                            ),
                            decoration: _busquedaDecoration(
                              context,
                              prefixIcon: Icon(Icons.calendar_month),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  Icons.close /*color: _subtitleGrey*/,
                                ),
                                onPressed: _controller.clearFechaSeleccionada,
                              ),
                            ),
                          )
                        : TextField(
                            controller: _controller.buscarcontroller,
                            decoration: _busquedaDecoration(
                              context,
                              hintText: 'Buscar obra',
                              prefixIcon: Icon(
                                Icons.search,
                                color: _subtitleGrey,
                              ),
                              suffixIcon: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (queryTrim.isNotEmpty)
                                    IconButton(
                                      icon: Icon(
                                        Icons.clear,
                                        //color: _subtitleGrey,
                                      ),
                                      onPressed: () {
                                        _controller.clearSearch();
                                        FocusManager.instance.primaryFocus
                                            ?.unfocus();
                                      },
                                    ),
                                  IconButton(
                                    onPressed: () => _abrirCalendario(context),
                                    icon: Icon(
                                      Icons.calendar_month,
                                      //color: _subtitleGrey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                  ),
                  Filtroboton(
                    estadoseleccionado: _controller.estadoSeleccionado,
                    onEstadosSeleccionados: _controller.setEstadosSeleccionados,
                  ),
                ],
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
                    context.push('/submennu_obra', extra: item);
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
                              estadoRemisionLabel(
                                EstadoRemision.fromString(
                                  obra.estado.toString(),
                                ),
                              ),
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

class Filtroboton extends StatefulWidget {
  const Filtroboton({
    super.key,
    required this.estadoseleccionado,
    required this.onEstadosSeleccionados,
  });

  final EstadoRemision? estadoseleccionado;
  final ValueChanged<EstadoRemision?> onEstadosSeleccionados;

  @override
  State<Filtroboton> createState() => _FiltrobotonState();
}

class _FiltrobotonState extends State<Filtroboton> {
  static const _filtroEstados = [
    EstadoRemision.creado,
    EstadoRemision.enTransito,
    EstadoRemision.finalizado,
    EstadoRemision.anulado,
  ];

  @override
  Widget build(BuildContext context) {
    final scale = context.scale;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SizedBox(
        height: 35 * scale,
        child: ListView.separated(
          // Fix: itemBuilder incompleto; faltaban args de _FiltroporBoton.
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
          scrollDirection: Axis.horizontal,
          itemCount: _filtroEstados.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            final estado = _filtroEstados[index];
            final seleccionado = widget.estadoseleccionado == estado;
            final color = EstadoColorUtils.colorEstados(estado.code.toString());

            return _FiltroporBoton(
              text: estadoRemisionLabel(estado),
              color: color,
              seleccionado: seleccionado,
              textseleccionado: false,
              ontap: () {
                widget.onEstadosSeleccionados(seleccionado ? null : estado);
              },
            );
          },
        ),
      ),
    );
  }
}

class _FiltroporBoton extends StatelessWidget {
  final String text;
  final Color color;
  final bool seleccionado;
  final bool textseleccionado;
  final VoidCallback ontap;

  const _FiltroporBoton({
    required this.text,
    required this.color,
    required this.seleccionado,
    required this.textseleccionado,
    required this.ontap,
  });

  @override
  Widget build(BuildContext context) {
    final scale = context.scale;
    final fontScale = context.fontScale;
    return InkWell(
      onTap: ontap,
      borderRadius: BorderRadius.circular(5),
      splashColor: color.withValues(alpha: 0.2),
      child: Container(
        width: 130 * scale,
        height: 50 * scale,
        decoration: BoxDecoration(
          color: seleccionado
              ? color.withValues(alpha: 0.12)
              : Color.fromARGB(255, 250, 250, 250),
          borderRadius: BorderRadius.circular(5),
          border: Border.all(
            color: seleccionado ? color : Colors.black.withValues(alpha: 0.1),
            width: seleccionado ? 1.5 : 1,
          ),
        ),
        child: Center(
          child: Text(
            text,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: seleccionado
                  ? (textseleccionado ? Colors.black : color)
                  : Colors.black,
              fontSize: 12 * fontScale,
            ),
          ),
        ),
      ),
    );
  }
}
