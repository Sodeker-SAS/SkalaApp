import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/utils/noconformidad_media_picker.dart';

// Refactor: auditoría 2026-09-28 (P3-11) — miniaturas de evidencia fuera de
// registrar_noconformidad_page.dart.
class RegistrarImagenesStrip extends StatelessWidget {
  const RegistrarImagenesStrip({
    super.key,
    required this.imagenPaths,
    required this.cardRadius,
    required this.onRemove,
  });

  final List<String> imagenPaths;
  final BorderRadius cardRadius;
  final ValueChanged<int> onRemove;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 88,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: imagenPaths.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final path = imagenPaths[index];
          return Stack(
            children: [
              // Fix: tap en miniatura → zoom a pantalla completa.
              GestureDetector(
                onTap: () => openNoconformidadImagenViewer(
                  context,
                  rutas: List<String>.from(imagenPaths),
                  indiceInicial: index,
                ),
                child: ClipRRect(
                  borderRadius: cardRadius,
                  child: Image.file(
                    File(path),
                    width: 88,
                    height: 88,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      width: 88,
                      height: 88,
                      color: AppColors.remisionBodyBackground,
                      child: Icon(
                        Icons.broken_image_outlined,
                        color: AppColors.textGrey,
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 2,
                right: 2,
                child: InkWell(
                  onTap: () => onRemove(index),
                  child: const CircleAvatar(
                    radius: 12,
                    backgroundColor: Colors.black54,
                    child: Icon(Icons.close, size: 14, color: Colors.white),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
