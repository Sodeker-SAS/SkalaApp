import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/core/build_context_extension.dart';
import 'package:skala/core/di/app_composition.dart';
import 'package:skala/domian/entities/noconformidad/noconformidad.dart';
import 'package:skala/domian/entities/obra.dart';
import 'package:skala/presentation/controller/noconformidades_controller.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/utils/estado_color_utils.dart';
import 'package:skala/presentation/utils/estado_noconformidad_ui.dart';
import 'package:skala/presentation/utils/noconformidad_media_picker.dart';
import 'package:skala/presentation/widgets/remision_header.dart';
import 'package:skala/presentation/widgets/seleccionar_op_noconformidad_sheet.dart';

// Fix: Scope cablea controller vía DI; la page no instancia repos ni mocks.
class NoconformidadesScope extends StatefulWidget {
  const NoconformidadesScope({super.key, this.obra});

  final Obra? obra;

  @override
  State<NoconformidadesScope> createState() => _NoconformidadesScopeState();
}

class _NoconformidadesScopeState extends State<NoconformidadesScope> {
  late final NoconformidadesController _controller =
      createNoconformidadesController();

  @override
  void initState() {
    super.initState();
    _controller.cargar();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return NoconformidadesPage(controller: _controller, obra: widget.obra);
  }
}

class NoconformidadesPage extends StatelessWidget {
  const NoconformidadesPage({super.key, required this.controller, this.obra});

  final NoconformidadesController controller;
  final Obra? obra;

  // Fix: tintes alineados con registrar_noconformidad_page (módulo NC coherente).
  static final _iconBg = AppColors.secondary.withValues(alpha: 0.12);
  static final _cardBorder = Colors.grey.shade200;
  static const _cardRadius = BorderRadius.all(Radius.circular(14));

  // Fix: NC usa modo=codigo (no busca remisión); luego registra y guarda.
  Future<void> _escanearYRegistrar(BuildContext context) async {
    final codigo = await context.push<String>('/scaner?modo=codigo');
    if (codigo == null || !context.mounted) return;
    await _abrirRegistroConCodigo(context, codigo);
  }

  // Fix: FAB + lista OPs → mismo destino que el escaneo (registro NC).
  Future<void> _seleccionarOpYRegistrar(BuildContext context) async {
    final detalle = await showSeleccionarOpNoconformidadSheet(
      context,
      controller: controller,
    );
    if (detalle == null || !context.mounted) return;
    await _abrirRegistroConCodigo(context, detalle.op.toString());
  }

  Future<void> _abrirRegistroConCodigo(
    BuildContext context,
    String codigo,
  ) async {
    final borrador = await controller.buscarPorCodigo(codigo);
    if (!context.mounted) return;
    if (borrador == null) {
      if (controller.errorMessage != null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(controller.errorMessage!)));
      }
      return;
    }

    final guardada = await context.push<Noconformidad>(
      '/noconformidad_registro',
      extra: borrador,
    );
    if (guardada == null || !context.mounted) return;
    controller.guardar(guardada);
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final headerTotal = topInset + remisionHeaderHeight;
    final titulo = obra?.obra ?? 'No conformidades';

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.remisionBodyBackground,
        body: Column(
          children: [
            RemisionHeader(
              height: headerTotal,
              onBack: () => context.pop(),
              title: titulo,
              subtitle: 'Registro de no conformidades',
              compactTypography: true,
            ),
            Expanded(
              child: ListenableBuilder(
                listenable: controller,
                builder: (context, _) => _buildBody(context),
              ),
            ),
          ],
        ),
        // Fix: FAB + encima del escáner; abre modal de OPs sin quitar el flujo QR.
        floatingActionButton: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Material(
              elevation: 4,
              shadowColor: AppColors.primary.withValues(alpha: 0.3),
              shape: const CircleBorder(),
              color: AppColors.primary,
              child: InkWell(
                onTap: () => _seleccionarOpYRegistrar(context),
                customBorder: const CircleBorder(),
                child: SizedBox(
                  width: 64,
                  height: 64,
                  child: Icon(Icons.add, size: 28, color: AppColors.text3),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Material(
              elevation: 6,
              shadowColor: AppColors.secondary.withValues(alpha: 0.35),
              shape: const CircleBorder(),
              color: AppColors.secondary,
              child: InkWell(
                onTap: () => _escanearYRegistrar(context),
                customBorder: const CircleBorder(),
                child: SizedBox(
                  width: 70,
                  height: 70,
                  child: Icon(
                    Icons.qr_code_scanner,
                    size: 30,
                    color: AppColors.text3,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (controller.cargando) {
      return const Center(child: CircularProgressIndicator());
    }

    // Fix: error de escaneo usa snackbar; no tapa la lista si ya hay items.
    if (controller.errorMessage != null && controller.items.isEmpty) {
      return _EstadoVacio(
        icon: Icons.error_outline,
        iconColor: AppColors.danger,
        titulo: 'No se pudo cargar',
        mensaje: controller.errorMessage!,
        iconBg: AppColors.danger.withValues(alpha: 0.1),
      );
    }

    final items = controller.items;
    if (items.isEmpty) {
      return _EstadoVacio(
        icon: Icons.qr_code_scanner,
        iconColor: AppColors.secondary,
        titulo: 'Sin no conformidades',
        mensaje:
            'Escanea el código QR de un artículo para registrar una no conformidad.',
        iconBg: _iconBg,
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      children: [
        _ResumenLista(total: items.length),
        const SizedBox(height: 12),
        ...items.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _NoconformidadTile(
              key: ValueKey(item.id),
              item: item,
              iconBg: _iconBg,
              cardBorder: _cardBorder,
              cardRadius: _cardRadius,
            ),
          ),
        ),
      ],
    );
  }
}

class _ResumenLista extends StatelessWidget {
  const _ResumenLista({required this.total});

  final int total;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(Icons.report_problem_outlined, size: 18, color: AppColors.primary),
        const SizedBox(width: 8),
        Text(
          'Registros ($total)',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 15 * context.fontScale,
            color: AppColors.primary,
          ),
        ),
      ],
    );
  }
}

class _EstadoVacio extends StatelessWidget {
  const _EstadoVacio({
    required this.icon,
    required this.iconColor,
    required this.titulo,
    required this.mensaje,
    required this.iconBg,
  });

  final IconData icon;
  final Color iconColor;
  final String titulo;
  final String mensaje;
  final Color iconBg;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
              child: Icon(icon, size: 34, color: iconColor),
            ),
            const SizedBox(height: 16),
            Text(
              titulo,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 17 * context.fontScale,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              mensaje,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.text2,
                fontSize: 14 * context.fontScale,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NoconformidadTile extends StatefulWidget {
  const _NoconformidadTile({
    super.key,
    required this.item,
    required this.iconBg,
    required this.cardBorder,
    required this.cardRadius,
  });

  final Noconformidad item;
  final Color iconBg;
  final Color cardBorder;
  final BorderRadius cardRadius;

  @override
  State<_NoconformidadTile> createState() => _NoconformidadTileState();
}

class _NoconformidadTileState extends State<_NoconformidadTile> {
  bool _expandido = false;

  Noconformidad get item => widget.item;

  void _alternarExpansion() => setState(() => _expandido = !_expandido);

  bool get _tieneDetalle =>
      item.observacion.trim().isNotEmpty || item.imagenPaths.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final colorEstado = EstadoNoconformidadColorUtils.colorDe(item.estado);
    final labelEstado = estadoNoconformidadLabel(item.estado);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: _tieneDetalle ? _alternarExpansion : null,
            borderRadius: widget.cardRadius,
            child: _NcCardShell(
              colorFranja: colorEstado,
              cardBorder: widget.cardBorder,
              cardRadius: widget.cardRadius,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: colorEstado.withValues(alpha: 0.12),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.warning_amber_rounded,
                            size: 24,
                            color: colorEstado,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'OP ${item.op}',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14 * context.fontScale,
                              color: AppColors.primary,
                              height: 1.2,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: colorEstado.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            labelEstado,
                            style: TextStyle(
                              color: colorEstado,
                              fontWeight: FontWeight.w700,
                              fontSize: 10 * context.fontScale,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _MetaFilaNc(
                      icon: Icons.article_outlined,
                      texto: item.descripcion.toUpperCase(),
                    ),
                    const SizedBox(height: 6),
                    /*_MetaFilaNc(
                      icon: Icons.inventory_2_outlined,
                      texto: 'Articulos: ${item.articulos}',
                    ),*/
                    if (_tieneDetalle) ...[
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Icon(
                            _expandido
                                ? Icons.keyboard_arrow_up
                                : Icons.keyboard_arrow_down,
                            size: 20,
                            color: AppColors.text2,
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
        AnimatedCrossFade(
          firstChild: const SizedBox.shrink(),
          secondChild: _DetalleExpandidoNc(
            item: item,
            iconBg: widget.iconBg,
            cardBorder: widget.cardBorder,
            cardRadius: widget.cardRadius,
          ),
          crossFadeState: _expandido
              ? CrossFadeState.showSecond
              : CrossFadeState.showFirst,
          duration: const Duration(milliseconds: 200),
          sizeCurve: Curves.easeInOut,
        ),
      ],
    );
  }
}

class _NcCardShell extends StatelessWidget {
  const _NcCardShell({
    required this.colorFranja,
    required this.cardBorder,
    required this.cardRadius,
    required this.child,
  });

  final Color colorFranja;
  final Color cardBorder;
  final BorderRadius cardRadius;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: cardRadius,
        border: Border.all(color: cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 5, color: colorFranja),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}

class _MetaFilaNc extends StatelessWidget {
  const _MetaFilaNc({required this.icon, required this.texto});

  final IconData icon;
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: AppColors.secondary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            texto,
            style: TextStyle(
              color: AppColors.text2,
              fontSize: 12 * context.fontScale,
              height: 1.35,
            ),
          ),
        ),
      ],
    );
  }
}

// Fix: card inferior (obs/fotos) solo al expandir el ítem; alineado al mock de detalle NC.
class _DetalleExpandidoNc extends StatelessWidget {
  const _DetalleExpandidoNc({
    required this.item,
    required this.iconBg,
    required this.cardBorder,
    required this.cardRadius,
  });

  final Noconformidad item;
  final Color iconBg;
  final Color cardBorder;
  final BorderRadius cardRadius;

  @override
  Widget build(BuildContext context) {
    final observacion = item.observacion.trim();

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: cardRadius,
          border: Border.all(color: cardBorder),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (observacion.isNotEmpty) ...[
              _SeccionDetalleNc(
                icon: Icons.chat_bubble_outline,
                titulo: 'Descripción',
                iconBg: iconBg,
                child: Text(
                  observacion,
                  style: TextStyle(
                    color: AppColors.text2,
                    fontSize: 13 * context.fontScale,
                    height: 1.4,
                  ),
                ),
              ),
            ],
            if (item.imagenPaths.isNotEmpty) ...[
              if (observacion.isNotEmpty) const SizedBox(height: 16),
              _SeccionDetalleNc(
                icon: Icons.photo_camera_outlined,
                titulo: 'Evidencia fotográfica',
                iconBg: iconBg,
                child: SizedBox(
                  height: 120,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: item.imagenPaths.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 10),
                    itemBuilder: (context, index) {
                      final path = item.imagenPaths[index];
                      return GestureDetector(
                        onTap: () => openNoconformidadImagenViewer(
                          context,
                          rutas: item.imagenPaths,
                          indiceInicial: index,
                        ),
                        child: Stack(
                          children: [
                            ClipRRect(
                              borderRadius: cardRadius,
                              child: Image.file(
                                File(path),
                                width: 120,
                                height: 120,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => Container(
                                  width: 120,
                                  height: 120,
                                  color: AppColors.remisionBodyBackground,
                                  child: Icon(
                                    Icons.broken_image_outlined,
                                    color: AppColors.text2,
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              left: 8,
                              bottom: 8,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.55),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.photo_outlined,
                                      size: 12,
                                      color: Colors.white,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${index + 1}',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 11 * context.fontScale,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SeccionDetalleNc extends StatelessWidget {
  const _SeccionDetalleNc({
    required this.icon,
    required this.titulo,
    required this.iconBg,
    required this.child,
  });

  final IconData icon;
  final String titulo;
  final Color iconBg;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
              child: Icon(icon, size: 15, color: AppColors.secondary),
            ),
            const SizedBox(width: 8),
            Text(
              titulo,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 14 * context.fontScale,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        child,
      ],
    );
  }
}
