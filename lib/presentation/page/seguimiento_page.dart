import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/core/build_context_extension.dart';
import 'package:skala/core/di/app_composition.dart';
import 'package:skala/domian/entities/seguimiento/publicacion_seguimiento.dart';
import 'package:skala/presentation/controller/seguimiento_controller.dart';
import 'package:skala/presentation/page/seguimiento_imagen_viewer_page.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/utils/fecha_format_utils.dart';
import 'package:skala/presentation/widgets/adjuntar_seguimiento_sheet.dart';
import 'package:skala/presentation/widgets/remision_header.dart';
import 'package:skala/presentation/widgets/seguimiento_imagenes_grid.dart';

// Fix: scope crea/dispose el controller; la ruta y la page no lo instanician a mano.
class SeguimientoScope extends StatefulWidget {
  const SeguimientoScope({
    super.key,
    this.showHeader = true,
    this.codigoRemisionContexto,
    this.consecutivoObra,
  });

  final bool showHeader;
  final String? codigoRemisionContexto;
  // Fix: sin consecutivoObra el sheet de remisiones quedaba vacío (antes usaba '_').
  final String? consecutivoObra;

  @override
  State<SeguimientoScope> createState() => _SeguimientoScopeState();
}

class _SeguimientoScopeState extends State<SeguimientoScope> {
  // Fix: DI inyecta use cases; store compartido filtra por remisión cuando aplica.
  late final SeguimientoController _controller = createSeguimientoController(
    codigoRemisionContexto: widget.codigoRemisionContexto,
    consecutivoObra: widget.consecutivoObra,
  );

  @override
  void initState() {
    super.initState();
    _controller.cargarPublicaciones();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SeguimientoPage(
      showHeader: widget.showHeader,
      seguimientoController: _controller,
    );
  }
}

class SeguimientoPage extends StatefulWidget {
  const SeguimientoPage({
    super.key,
    this.showHeader = true,
    required this.seguimientoController,
  });

  final SeguimientoController seguimientoController;
  final bool showHeader;

  @override
  State<SeguimientoPage> createState() => _SeguimientoPageState();
}

class _SeguimientoPageState extends State<SeguimientoPage> {
  SeguimientoController get _controller => widget.seguimientoController;

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final headerTotal = topInset + remisionHeaderHeight;

    final body = ListenableBuilder(
      listenable: _controller,
      builder: (context, _) => _buildSeguimientoBody(context),
    );

    if (!widget.showHeader) {
      // Fix: sin Scaffold propio en modo embebido; TabBarView ya vive dentro del Scaffold del padre.
      return ColoredBox(color: AppColors.background, child: body);
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          children: [
            RemisionHeader(
              height: headerTotal,
              onBack: () => context.pop(),
              title: 'Seguimiento',
              compactTypography: true,
            ),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }

  // Fix: layout tipo chat — lista/empty state + composer fijo inferior (referencia Novedades).
  Widget _buildSeguimientoBody(BuildContext context) {
    return Column(
      children: [
        Expanded(child: _buildPublicaciones(context)),
        SafeArea(top: false, child: _buildComposer(context)),
      ],
    );
  }

  Widget _buildPublicaciones(BuildContext context) {
    if (_controller.cargandoPublicaciones) {
      return const Center(child: CircularProgressIndicator());
    }

    final publicaciones = _controller.publicaciones;
    if (publicaciones.isEmpty) {
      return _buildEmptyState(context);
    }

    return ListView.separated(
      controller: _controller.listScrollController,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      itemCount: publicaciones.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) =>
          _buildObservacionPostCard(publicaciones[index]),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            'assets/icons/sin_seguimiento.png',
            width: 88,
            height: 88,
          ),
          const SizedBox(height: 12),
          Text(
            'Sin seguimiento',
            style: TextStyle(
              fontSize: 16 * context.fontScale,
              fontWeight: FontWeight.w500,
              color: AppColors.textBlack,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildComposer(BuildContext context) {
    final remisionesAdjuntas = _controller.remisionesAdjuntas;
    final imagenes = _controller.imagenesAdjuntas;

    return Material(
      color: AppColors.background,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (imagenes.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                child: SizedBox(
                  height: 88,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: imagenes.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final ruta = imagenes[index];
                      return Stack(
                        children: [
                          GestureDetector(
                            onTap: () => openSeguimientoImagenViewer(
                              context,
                              rutas: imagenes,
                              indiceInicial: index,
                            ),
                            child: ClipRRect(
                              borderRadius: AppBorderRadius.circular,
                              child: Image.file(
                                File(ruta),
                                height: 88,
                                width: 88,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          Positioned(
                            top: 0,
                            right: 0,
                            child: IconButton(
                              visualDensity: VisualDensity.compact,
                              onPressed: () =>
                                  _controller.quitarImagenAdjunta(ruta),
                              icon: const Icon(Icons.close, size: 18),
                              style: IconButton.styleFrom(
                                backgroundColor: Colors.black54,
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            if (remisionesAdjuntas.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final remision in remisionesAdjuntas)
                      InputChip(
                        avatar: Icon(
                          Icons.description_outlined,
                          size: 18,
                          color: AppColors.secondary,
                        ),
                        label: Text('Remisión ${remision.codigoRemision}'),
                        onDeleted: () =>
                            _controller.quitarRemisionAdjunta(remision),
                      ),
                  ],
                ),
              ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                IconButton(
                  // Fix: en tab Detalles (showHeader:false) el modal no muestra Remisiones.
                  onPressed: () => showAdjuntarSeguimientoSheet(
                    context,
                    controller: _controller,
                    mostrarOpcionRemisiones: widget.showHeader,
                  ),
                  icon: Icon(Icons.attach_file, color: AppColors.textGrey),
                  tooltip: 'Adjuntar',
                ),
                Expanded(
                  child: TextField(
                    controller: _controller.borradorController,
                    minLines: 1,
                    maxLines: 4,
                    textInputAction: TextInputAction.newline,
                    decoration: InputDecoration(
                      // Fix: mismo copy del mock Novedades.
                      hintText: 'Añadir una novedad...',
                      hintStyle: TextStyle(
                        color: AppColors.textGrey,
                        fontSize: 14 * context.fontScale,
                      ),
                      filled: true,
                      fillColor: AppColors.background,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide(color: AppColors.secondary),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                IconButton(
                  onPressed: _controller.publicando
                      ? null
                      : _controller.publicarSeguimiento,
                  icon: Icon(Icons.send, color: AppColors.secondary),
                  tooltip: 'Enviar',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildObservacionPostCard(PublicacionSeguimiento publicacion) {
    final texto = publicacion.texto.trim();

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: AppBorderRadius.circular,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  child: Image.asset('assets/icons/Usuario.png'),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Nombre del usuario',
                        style: TextStyle(
                          fontSize: 14 * context.fontScale,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        formatearFechaSeguimiento(publicacion.fecha),
                        style: TextStyle(
                          fontSize: 12 * context.fontScale,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
                // Fix: icono basura del mock Novedades (visual; acción aún no cableada).
              ],
            ),
            if (texto.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(texto, style: TextStyle(fontSize: 14 * context.fontScale)),
            ],
            if (publicacion.tieneImagenes) ...[
              const SizedBox(height: 10),
              // Fix: collage cover 1+2 como el mock Novedades.
              SeguimientoImagenesGrid(rutas: publicacion.rutasImagen),
            ],
            // Fix: en tab de remisión el código ya está en el header; no duplicar chips.
            if (!_controller.esContextoRemision &&
                publicacion.codigosRemision.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final codigo in publicacion.codigosRemision)
                    Chip(
                      visualDensity: VisualDensity.compact,
                      label: Text(
                        'Nº $codigo',
                        style: TextStyle(fontSize: 11 * context.fontScale),
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
