import 'package:material_ui/material_ui.dart';
import 'package:skala/presentation/page/widget/camara/camara_cinculo_conrtol.dart';
import 'package:skala/presentation/page/widget/camara/camara_shutter_button.dart';

// Refactor: auditoría 2026-09-28 (P3-11) — fila flash / shutter / flip fuera
// de camera_page.dart.
class CamaraBottomControls extends StatelessWidget {
  const CamaraBottomControls({
    super.key,
    required this.flashOn,
    required this.capturando,
    required this.cambiandoCamara,
    required this.onToggleFlash,
    required this.onCapture,
    required this.onSwitchCamera,
  });

  final bool flashOn;
  final bool capturando;
  final bool cambiandoCamara;
  final VoidCallback onToggleFlash;
  final VoidCallback onCapture;
  final VoidCallback onSwitchCamera;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        CamaraCinculoConrtol(
          size: 52,
          onTap: onToggleFlash,
          child: Icon(
            flashOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
            color: Colors.black87,
            size: 24,
          ),
        ),
        CamaraShutterButton(
          cargando: capturando,
          onTap: capturando ? null : onCapture,
        ),
        CamaraCinculoConrtol(
          size: 52,
          onTap: cambiandoCamara ? null : onSwitchCamera,
          child: cambiandoCamara
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(
                  Icons.cameraswitch_rounded,
                  color: Colors.black87,
                  size: 24,
                ),
        ),
      ],
    );
  }
}
