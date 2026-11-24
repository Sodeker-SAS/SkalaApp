import 'package:material_ui/material_ui.dart';
import 'package:skala/domain/entities/pieza_obra.dart';
import 'package:skala/presentation/controller/detalles_remision_detalles_controller.dart';
import 'package:skala/presentation/page/widget/detalles_remision/detalles/detalles_tomar_foto_button.dart';
import 'package:skala/presentation/page/widget/registrar_no_conformidades/registrar_imagenes_strip.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/theme/busqueda_input_decoration.dart';
import 'package:skala/presentation/theme/locked_field_border.dart';
import 'package:skala/presentation/utils/noconformidad_media_picker.dart';

class DetallesObservacionesPage extends StatefulWidget {
  const DetallesObservacionesPage({
    super.key,
    required this.detallesController,
    required this.pieces,
    this.isSigned = false,
  });

  final DetallesRemisionDetallesController detallesController;
  // Fix: RECIBIDO por pieza; decide si la observación/cámara es obligatoria.
  final List<PiezaObra> pieces;
  // Fix: con firma RECIBIDO POR o estado 5 no se toman fotos ni se edita.
  final bool isSigned;

  @override
  State<DetallesObservacionesPage> createState() =>
      DetallesObservacionesPageState();
}

class DetallesObservacionesPageState extends State<DetallesObservacionesPage> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.detallesController.observaciones,
    );
    // Fix: hydrate local puede llegar después del initState.
    widget.detallesController.addListener(_syncObservacionesFromController);
  }

  @override
  void dispose() {
    widget.detallesController.removeListener(_syncObservacionesFromController);
    _controller.dispose();
    super.dispose();
  }

  void _syncObservacionesFromController() {
    final nextValue = widget.detallesController.observaciones;
    if (_controller.text != nextValue) {
      _controller.text = nextValue;
    }
  }

  Future<void> _tomarFoto() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final path = await pickNoconformidadFotoCamara(context);
    if (path == null || !mounted) return;
    widget.detallesController.agregarFoto(path);
  }

  // Fix: bloqueado → fondo gris claro y borde gris (también al tocarlo).
  InputDecoration _decoration(BuildContext context, bool locked) {
    final decoration = observacionesInputDecoration(
      context,
      labelText: 'OBSERVACIONES',
      fillColor: locked ? AppColors.lockedFieldFill : AppColors.background,
    );
    if (!locked) return decoration;
    final border = lockedFieldBorder(radius: AppBorderRadius.circular);
    return decoration.copyWith(
      border: border,
      enabledBorder: border,
      focusedBorder: border,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.detallesController,
      builder: (context, _) {
        // Fix: si RECIBIDO no coincide, observaciones obligatorias antes de mostrar FIRMAR.
        final controller = widget.detallesController;
        // Fix: la cámara aparece solo si RECIBIDO no coincide con lo enviado.
        // Fix: firmada/estado 5 o recepción locked → observaciones bloqueadas.
        final locked = widget.isSigned || controller.recepcionLocked;
        final showPhotoButton =
            !widget.isSigned &&
            !controller.recepcionLocked &&
            controller.requiereObservacion(widget.pieces);

        return Padding(
          padding: const EdgeInsets.fromLTRB(12, 16, 12, 16),
          child: Column(
            children: [
              TextField(
                controller: _controller,
                minLines: 2,
                maxLines: null,
                readOnly: locked,
                // Fix: bloqueado → no toma foco (sin cursor ni borde de color).
                canRequestFocus: !locked,
                onChanged: locked
                    ? null
                    : widget.detallesController.actualizarObservaciones,
                style: locked ? TextStyle(color: AppColors.textGrey) : null,
                decoration: _decoration(context, locked),
              ),
              if (showPhotoButton) ...[
                // Fix: miniaturas de las fotos tomadas, encima del botón de cámara.
                if (controller.imagePaths.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  RegistrarImagenesStrip(
                    imagenPaths: controller.imagePaths,
                    cardRadius: AppBorderRadius.circular,
                    onRemove: controller.quitarFoto,
                  ),
                ],
                const SizedBox(height: 10),
                Padding(
                  // Fix: mismo ancho que FIRMAR (margen 16 vs 12 de la sección).
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: DetallesTomarFotoButton(
                    photoCount: controller.imagePaths.length,
                    onPressed: _tomarFoto,
                  ),
                ),
                // Fix: separación extra para no tocar FIRMAR sin querer.
                const SizedBox(height: 24),
              ],
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }
}
