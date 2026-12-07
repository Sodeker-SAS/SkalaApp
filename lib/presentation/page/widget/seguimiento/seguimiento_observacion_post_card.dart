import 'package:material_ui/material_ui.dart';
import 'package:skala/presentation/utils/build_context_extension.dart';
import 'package:skala/domain/entities/seguimiento/publicacion_seguimiento.dart';
import 'package:skala/presentation/controller/seguimiento_controller.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_text_style.dart';
import 'package:skala/presentation/utils/fecha_format_utils.dart';
import 'package:skala/presentation/widgets/seguimiento_imagenes_grid.dart';

// Refactor: auditoría 2026-09-28 (P3-11) — card de publicación en su propio
// archivo (antes en seguimiento_composer_page.dart).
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
