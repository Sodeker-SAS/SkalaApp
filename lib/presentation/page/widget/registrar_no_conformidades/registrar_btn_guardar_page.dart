import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/core/build_context_extension.dart';
import 'package:skala/domian/entities/noconformidad/noconformidad.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/widgets/app_alert_dialog.dart';

// Fix: recibe el controller y las rutas de imagen del padre en vez de
// duplicarlos como estado local — la duplicación dejaba el controller sin
// inicializar (crash al guardar) y las imágenes siempre vacías.
class RegistrarBtnGuardarPage extends StatelessWidget {
  const RegistrarBtnGuardarPage({
    super.key,
    required this.borrador,
    required this.observacionController,
    required this.imagenPaths,
  });

  final Noconformidad borrador;
  final TextEditingController observacionController;
  final List<String> imagenPaths;

  static final _cardRadius = AppBorderRadius.circular;

  Future<void> _onGuardarPressed(BuildContext context) async {
    final observacion = observacionController.text.trim();

    if (observacion.isEmpty) {
      await AppAlertDialog.showMensaje(
        context: context,
        titulo: 'Observación requerida',
        mensaje:
            'Debes escribir una observación para registrar la no conformidad.',
        botonColor: AppColors.secondary,
      );
      return;
    }

    final confirmado = await AppAlertDialog.showConfirmacion(
      context: context,
      titulo: '¿Confirmar guardado?',
      mensaje:
          'Se registrará la no conformidad con la observación y evidencias ingresadas.',
      cancelarTexto: 'Cancelar',
      confirmarTexto: 'Guardar',
      confirmarColor: AppColors.secondary,
      iconAsset: 'assets/icons/confirma.svg',
    );
    if (!context.mounted || confirmado != true) return;

    final guardada = borrador.copyWith(
      observacion: observacion,
      imagenPaths: List<String>.from(imagenPaths),
    );
    context.pop(guardada);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 28),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.secondary,
            shape: RoundedRectangleBorder(borderRadius: _cardRadius),
          ),
          onPressed: () => _onGuardarPressed(context),
          icon: Icon(Icons.save_outlined, color: AppColors.textWhite, size: 22),
          label: Text(
            'Guardar',
            style: TextStyle(
              fontSize: 16 * context.fontScale,
              fontWeight: FontWeight.w700,
              color: AppColors.textWhite,
            ),
          ),
        ),
      ),
    );
  }
}
