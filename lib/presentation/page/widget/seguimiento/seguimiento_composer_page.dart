import 'dart:io';

import 'package:flutter/material.dart';
import 'package:skala/core/build_context_extension.dart';
import 'package:skala/domain/entities/seguimiento/publicacion_seguimiento.dart';
import 'package:skala/presentation/controller/seguimiento_controller.dart';
import 'package:skala/presentation/page/seguimiento_imagen_viewer_page.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/theme/app_text_style.dart';
import 'package:skala/presentation/utils/fecha_format_utils.dart';
import 'package:skala/presentation/widgets/adjuntar_seguimiento_sheet.dart';
import 'package:skala/presentation/widgets/seguimiento_imagenes_grid.dart';

// Fix: composer extraído de seguimiento_page; mostrarOpcionRemisiones viene
// del padre (StatelessWidget no tiene `widget.showHeader`).
class SeguimientoComposerPage extends StatelessWidget {
  const SeguimientoComposerPage({
    super.key,
    required this.controller,
    this.mostrarOpcionRemisiones = true,
  });

  final SeguimientoController controller;
  final bool mostrarOpcionRemisiones;

  @override
  Widget build(BuildContext context) {
    final remisionesAdjuntas = controller.remisionesAdjuntas;
    final imagenes = controller.imagenesAdjuntas;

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
                                  controller.quitarImagenAdjunta(ruta),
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
                            controller.quitarRemisionAdjunta(remision),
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
                    controller: controller,
                    mostrarOpcionRemisiones: mostrarOpcionRemisiones,
                  ),
                  icon: Icon(Icons.attach_file, color: AppColors.textGrey),
                  tooltip: 'Adjuntar',
                ),
                Expanded(
                  child: TextField(
                    controller: controller.borradorController,
                    minLines: 1,
                    maxLines: 4,
                    textInputAction: TextInputAction.newline,
                    decoration: InputDecoration(
                      hintText: 'Añadir una novedad...',
                      hintStyle: TextStyle(
                        color: AppColors.textGrey,
                        fontSize: AppFontSizes.body * context.fontScale,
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
                  onPressed: controller.publicando
                      ? null
                      : () {
                          // Fix: ocultar el teclado al enviar el seguimiento.
                          FocusManager.instance.primaryFocus?.unfocus();
                          controller.publicarSeguimiento();
                        },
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
}

// Fix: card de publicación en archivo del composer; recibe context vía build.
class SeguimientoObservacionPostCard extends StatelessWidget {
  const SeguimientoObservacionPostCard({
    super.key,
    required this.controller,
    required this.publicacion,
  });

  final SeguimientoController controller;
  final PublicacionSeguimiento publicacion;

  @override
  Widget build(BuildContext context) {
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
                          fontSize: AppFontSizes.body * context.fontScale,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        formatearFechaSeguimiento(publicacion.fecha),
                        style: TextStyle(
                          fontSize: AppFontSizes.caption * context.fontScale,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (texto.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                texto,
                style: TextStyle(
                  fontSize: AppFontSizes.body * context.fontScale,
                ),
              ),
            ],
            if (publicacion.tieneImagenes) ...[
              const SizedBox(height: 10),
              SeguimientoImagenesGrid(rutas: publicacion.rutasImagen),
            ],
            if (!controller.esContextoRemision &&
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
                        style: TextStyle(
                          fontSize: AppFontSizes.caption * context.fontScale,
                        ),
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
