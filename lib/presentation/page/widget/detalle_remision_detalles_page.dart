import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/core/build_context_extension.dart';
import 'package:skala/domian/entities/detalles_remision/detalles_remision_detalles.dart';
import 'package:skala/presentation/controller/detalles_remision/detalles_remision_detalles_controller.dart';
import 'package:skala/presentation/controller/detalles_remision_controller.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/theme/busqueda_input_decoration.dart';

class DetalleRemisionDetallesPage extends StatelessWidget {
  const DetalleRemisionDetallesPage({
    super.key,
    required this.controller,
    required this.detallesController,
  });

  final InfoEstucturaController controller;
  final DetallesRemisionDetallesController detallesController;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ListenableBuilder(
            listenable: controller,
            builder: (context, _) {
              final detalles = controller.detallesRemisionDetalles;

              if (detalles == null) {
                return const Center(child: CircularProgressIndicator());
              }

              if (detalles.isEmpty) {
                return CustomScrollView(
                  slivers: [
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Text(
                          'No hay artículos en esta remisión',
                          style: TextStyle(color: AppColors.text2),
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: _Observaciones(
                        detallesController: detallesController,
                        detalles: const [],
                      ),
                    ),
                  ],
                );
              }

              // Fix: observaciones al final del scroll; un solo CustomScrollView evita ListView anidado en Column.
              return CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.only(left: 12, right: 12, top: 3),
                    sliver: SliverList.separated(
                      itemCount: detalles.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) => _ArticulosLista(
                        detalle: detalles[index],
                        detallesController: detallesController,
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: _Observaciones(
                      detallesController: detallesController,
                      detalles: detalles,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        ListenableBuilder(
          listenable: Listenable.merge([controller, detallesController]),
          builder: (context, _) {
            final detalles = controller.detallesRemisionDetalles;
            if (detalles == null ||
                !detallesController.activarFirma(detalles)) {
              return const SizedBox.shrink();
            }
            return _BotonFirma();
          },
        ),
      ],
    );
  }
}

class _ArticulosLista extends StatelessWidget {
  const _ArticulosLista({
    required this.detalle,
    required this.detallesController,
  });

  final DetallesRemisionDetalles detalle;
  final DetallesRemisionDetallesController detallesController;

  // Fix: mismo ancho/alto en ambas columnas para alinear títulos y controles.
  static const _columnaAncho = 70.0;
  static const _controlAlto = 42.0;

  @override
  Widget build(BuildContext context) {
    final fontScale = context.fontScale;

    return Material(
      elevation: 2,
      shadowColor: Colors.black.withValues(alpha: 0.08),
      borderRadius: AppBorderRadius.circular,
      clipBehavior: Clip.antiAlias,
      color: Colors.white,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 6,
              // Fix: IntrinsicHeight+stretch estira la franja; double.infinity revienta en ListView.
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: const BorderRadius.only(
                  topLeft: AppBorderRadius.radius,
                  bottomLeft: AppBorderRadius.radius,
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Row(
                            children: [
                              Text(
                                'OP: ',
                                style: TextStyle(
                                  fontSize: 14 * fontScale,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.text1,
                                ),
                              ),
                              Text(
                                ' ${detalle.op}',
                                style: TextStyle(
                                  fontSize: 14 * fontScale,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.text1,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            detalle.descripcion,
                            style: TextStyle(
                              fontSize: 13 * fontScale,
                              fontWeight: FontWeight.w600,
                              color: AppColors.text1,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    _CantidadRecibidoPanel(
                      op: detalle.op,
                      cantidad: detalle.cantidad,
                      columnaAncho: _columnaAncho,
                      controlAlto: _controlAlto,
                      fontScale: fontScale,
                      detallesController: detallesController,
                    ),
                    const SizedBox(width: 12),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CantidadRecibidoPanel extends StatefulWidget {
  const _CantidadRecibidoPanel({
    required this.op,
    required this.cantidad,
    required this.columnaAncho,
    required this.controlAlto,
    required this.fontScale,
    required this.detallesController,
  });

  final int op;
  final int cantidad;
  final double columnaAncho;
  final double controlAlto;
  final double fontScale;
  final DetallesRemisionDetallesController detallesController;

  @override
  State<_CantidadRecibidoPanel> createState() => _CantidadRecibidoPanelState();
}

class _CantidadRecibidoPanelState extends State<_CantidadRecibidoPanel> {
  late final TextEditingController _recibidoController;

  @override
  void initState() {
    super.initState();
    _recibidoController = TextEditingController(
      text: widget.detallesController.recibidoDe(widget.op),
    );
  }

  @override
  void dispose() {
    _recibidoController.dispose();
    super.dispose();
  }

  TextStyle get _labelStyle => TextStyle(
    fontSize: 11 * widget.fontScale,
    fontWeight: FontWeight.bold,
    color: AppColors.text2,
  );

  @override
  Widget build(BuildContext context) {
    // Fix: fila de títulos + fila de controles alinea CANTIDAD/RECIBIDO en la misma rejilla.
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            SizedBox(
              width: widget.columnaAncho,
              child: Text(
                'CANTIDAD',
                textAlign: TextAlign.center,
                style: _labelStyle,
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: widget.columnaAncho,
              child: Text(
                'RECIBIDO',
                textAlign: TextAlign.center,
                style: _labelStyle,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            ListenableBuilder(
              listenable: widget.detallesController,
              builder: (context, _) {
                return SizedBox(
                  width: widget.columnaAncho,
                  height: widget.controlAlto,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: widget.detallesController
                          .colorCantidadButton(widget.op, widget.cantidad),
                      foregroundColor: AppColors.text3,
                      minimumSize: Size(
                        widget.columnaAncho,
                        widget.controlAlto,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: AppBorderRadius.circular,
                      ),
                    ),
                    onPressed: () {
                      final value = widget.cantidad.toString();
                      _recibidoController.text = value;
                      widget.detallesController.actualizarRecibido(
                        widget.op,
                        value,
                      );
                    },
                    child: Text(widget.cantidad.toString()),
                  ),
                );
              },
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: widget.columnaAncho,
              height: widget.controlAlto,
              child: TextField(
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                textAlign: TextAlign.center,
                controller: _recibidoController,
                onChanged: (value) => widget.detallesController
                    .actualizarRecibido(widget.op, value),
                decoration: const InputDecoration(
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 10,
                  ),
                  border: OutlineInputBorder(),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Observaciones extends StatefulWidget {
  const _Observaciones({
    required this.detallesController,
    required this.detalles,
  });

  final DetallesRemisionDetallesController detallesController;
  final List<DetallesRemisionDetalles> detalles;

  @override
  State<_Observaciones> createState() => _ObservacionesState();
}

class _ObservacionesState extends State<_Observaciones> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.detallesController.observaciones,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.detallesController,
      builder: (context, _) {
        // Fix: si RECIBIDO no coincide, observaciones obligatorias antes de mostrar FIRMAR.

        return Padding(
          padding: const EdgeInsets.fromLTRB(12, 16, 12, 16),
          child: Column(
            children: [
              TextField(
                controller: _controller,
                minLines: 2,
                maxLines: null,
                onChanged: widget.detallesController.actualizarObservaciones,
                decoration: observacionesInputDecoration(
                  context,
                  labelText: 'OBSERVACIONES',
                  fillColor: AppColors.background,
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }
}

class _BotonFirma extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: SizedBox(
        width: double.infinity,
        height: 55,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.text3,
            shape: RoundedRectangleBorder(
              borderRadius: AppBorderRadius.circular,
            ),
          ),
          onPressed: () {
            FocusManager.instance.primaryFocus?.unfocus();
            context.push('/firma');
          },
          child: Text(
            'FIRMAR',
            style: TextStyle(
              fontSize: 16 * context.fontScale,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
