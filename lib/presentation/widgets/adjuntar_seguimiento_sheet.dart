import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:skala/presentation/utils/build_context_extension.dart';
import 'package:skala/domain/entities/seguimiento/seguimiento_image_source.dart';
import 'package:skala/presentation/controller/seguimiento_controller.dart';
import 'package:skala/presentation/page/widget/camara/camera_page.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/utils/seguimiento_galeria_picker.dart';
import 'package:skala/presentation/widgets/opciones_adjuntar_seguimientos.dart';

// Fix: modal Adjuntar en widget dedicado; la page solo lo abre (sin mezclar fetch/API).
Future<void> showAdjuntarSeguimientoSheet(
  BuildContext hostContext, {
  required SeguimientoController controller,
  // Fix: en tab DetallesRemision solo Galería/Cámara; Remisiones solo en ruta standalone.
  bool mostrarOpcionRemisiones = true,
}) {
  return showModalBottomSheet<void>(
    context: hostContext,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      // Fix: hostContext sobrevive al pop del sheet; se usa para abrir la lista de remisiones.
      return AdjuntarSeguimientoSheet(
        hostContext: hostContext,
        controller: controller,
        mostrarOpcionRemisiones: mostrarOpcionRemisiones,
      );
    },
  );
}

class AdjuntarSeguimientoSheet extends StatelessWidget {
  const AdjuntarSeguimientoSheet({
    super.key,
    required this.hostContext,
    required this.controller,
    this.mostrarOpcionRemisiones = true,
  });

  final BuildContext hostContext;
  final SeguimientoController controller;
  final bool mostrarOpcionRemisiones;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Adjuntar al seguimiento',
                style: TextStyle(
                  fontSize: 20 * context.fontScale,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textBlack,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                mostrarOpcionRemisiones
                    ? 'Imagen o remisiones de la lista.'
                    : 'Selecciona una imagen desde galería o cámara.',
                style: TextStyle(
                  fontSize: 14 * context.fontScale,
                  color: AppColors.textGrey,
                ),
              ),
              const SizedBox(height: 12),
              OpcionAdjuntar(
                icon: Icons.image_outlined,
                title: 'Galería',
                subtitle: 'Seleccionar imagen de la galería',
                onTap: () async {
                  Navigator.of(context).pop();
                  if (!hostContext.mounted) return;
                  // Fix: picker de galería; controller solo recibe rutas (sin ImagePicker).
                  final rutas = await pickSeguimientoImagenesDesdeGaleria();
                  if (rutas.isEmpty || !hostContext.mounted) return;
                  for (final ruta in rutas) {
                    controller.asignarImagenAdjunta(
                      ruta,
                      source: SeguimientoImageSource.gallery,
                    );
                  }
                },
              ),
              OpcionAdjuntar(
                icon: Icons.photo_camera_outlined,
                title: 'Cámara',
                subtitle: 'Tomar foto con la cámara',
                onTap: () async {
                  Navigator.of(context).pop();
                  if (!hostContext.mounted) return;
                  // Fix: cámara in-app (package camera); evita Activity del sistema que cierra la app.
                  final ruta = await openSeguimientoCamera(hostContext);
                  if (ruta == null || !hostContext.mounted) return;
                  controller.asignarImagenAdjunta(
                    ruta,
                    source: SeguimientoImageSource.camera,
                  );
                },
              ),
              if (mostrarOpcionRemisiones)
                // Fix: opción Remisiones solo fuera del tab DetallesRemision.
                OpcionAdjuntar(
                  icon: Icons.inventory_2_outlined,
                  title: 'Remisiones',
                  subtitle: 'Ver remisiones de la lista',
                  onTap: () async {
                    Navigator.of(context).pop();
                    if (!hostContext.mounted) return;
                    await showSeleccionarRemisionAdjuntoSheet(
                      hostContext,
                      controller: controller,
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}
