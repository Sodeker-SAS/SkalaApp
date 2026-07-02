import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/core/build_context_extension.dart';
import 'package:skala/core/di/app_composition.dart';
import 'package:skala/domian/entities/listado_estructuras.dart' as entity;
import 'package:skala/presentation/controller/listado_estructura_controller.dart';
import 'package:skala/presentation/utils/porcentaje_format_utils.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/widgets/remision_header.dart';

// Fix: solo separación visual bajo el header; headerTotal no va aquí porque el Column ya reserva su altura.
const _listadoEstructurasTopPadding = 10.0;

// Refactor: scope en el mismo archivo; la ruta crea/dispose el controller, la page solo lo consume.
class ListadoEstructurasScope extends StatefulWidget {
  const ListadoEstructurasScope({super.key});

  @override
  State<ListadoEstructurasScope> createState() =>
      _ListadoEstructurasScopeState();
}

class _ListadoEstructurasScopeState extends State<ListadoEstructurasScope> {
  late final ListadoEstructurasController _controller =
      createListadoEstructurasController();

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
  final ListadoEstructurasController controller;

  @override
  State<ListadoEstructuras> createState() => _ListadoEstructurasState();
}

class _ListadoEstructurasState extends State<ListadoEstructuras> {
  ListadoEstructurasController get _controller => widget.controller;

  @override
  void initState() {
    super.initState();
    _controller.cargarEstructuras();
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final headerTotal = topInset + remisionHeaderHeight;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.light,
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
                  title: 'LISTADO DE ESTRUCTURAS',
                ),
                Expanded(
                  child: _ListadoEstructuras(controller: widget.controller),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ListadoEstructuras extends StatelessWidget {
  const _ListadoEstructuras({required this.controller});
  final ListadoEstructurasController controller;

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
                  color: AppColors.text2,
                ),
              ),
            ),
          );
        }

        return Stack(
          children: [
            Opacity(
              opacity: controller.busy ? 0.5 : 1,
              child: CustomScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.only(
                      top: _listadoEstructurasTopPadding,
                    ),
                  ),
                  if (estructuras.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Text(
                          'No hay estructuras',
                          style: TextStyle(
                            fontSize: 14 * context.fontScale,
                            color: AppColors.text2,
                          ),
                        ),
                      ),
                    )
                  else
                    SliverList(
                      delegate: SliverChildBuilderDelegate((context, index) {
                        return Padding(
                          padding: const EdgeInsets.only(
                            bottom: 10,
                            left: 10,
                            right: 10,
                          ),
                          child: _ListadoEstructurasItem(
                            estructura: estructuras[index],
                            onTap: () {
                              context.push(
                                '/instalar',
                                extra: estructuras[index],
                              );
                            },
                          ),
                        );
                      }, childCount: estructuras.length),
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

class _ListadoEstructurasItem extends StatelessWidget {
  const _ListadoEstructurasItem({
    required this.estructura,
    required this.onTap,
  });
  final entity.ListadoEstructuras estructura;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // Fix: colorBadgePorcentaje evita colisión con el widget ListadoEstructuras del mismo archivo.
    final color = colorBadgePorcentaje(estructura.porcentajeInstalacion);
    final fontScale = context.fontScale;
    final medidas = '${estructura.alto} x ${estructura.ancho} m';

    return Material(
      elevation: 2,
      shadowColor: Colors.black.withValues(alpha: 0.08),
      borderRadius: AppBorderRadius.circular,
      clipBehavior: Clip.antiAlias,
      color: Colors.white,
      child: InkWell(
        onTap: onTap,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                width: 4,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: const BorderRadius.only(
                    topLeft: AppBorderRadius.radius,
                    bottomLeft: AppBorderRadius.radius,
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 14,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.window_rounded,
                          color: color,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              estructura.referencia,
                              style: TextStyle(
                                fontSize: 15 * fontScale,
                                fontWeight: FontWeight.w700,
                                color: AppColors.text1,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              estructura.ubicacion,
                              style: TextStyle(
                                fontSize: 12 * fontScale,
                                color: AppColors.text2,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              medidas,
                              style: TextStyle(
                                fontSize: 12 * fontScale,
                                color: AppColors.text2,
                              ),
                            ),
                            Text(
                              estructura.vidrio,
                              style: TextStyle(
                                fontSize: 12 * fontScale,
                                color: AppColors.text2,
                              ),
                            ),
                            Text(
                              estructura.color,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12 * fontScale,
                                color: AppColors.text2,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.12),
                          borderRadius: AppBorderRadius.circular,
                          border: Border.all(color: color, width: 1),
                        ),
                        child: Text(
                          porcentajeTexto(estructura.porcentajeInstalacion),
                          style: TextStyle(
                            fontSize: 13 * fontScale,
                            fontWeight: FontWeight.w700,
                            color: color,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
