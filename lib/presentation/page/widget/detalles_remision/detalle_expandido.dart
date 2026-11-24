import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:skala/presentation/utils/build_context_extension.dart';
import 'package:skala/domain/entities/noconformidad/noconformidad.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/utils/noconformidad_media_picker.dart';

class DetalleExpandidoNc extends StatelessWidget {
  const DetalleExpandidoNc({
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
                    color: AppColors.textGrey,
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
                                    color: AppColors.textGrey,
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
