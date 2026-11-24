import 'package:material_ui/material_ui.dart';
import 'package:skala/presentation/controller/instalar_controller.dart';
import 'package:skala/presentation/page/widget/instalar/instalar_progreso_paso_tile_page.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/widgets/app_alert_dialog.dart';
import 'package:skala/presentation/widgets/progresopaso.dart';

class IntalarProgresosBtnPage extends StatelessWidget {
  const IntalarProgresosBtnPage({super.key, required this.controller});

  final InstalarController controller;

  static const _pasos = <ProgresoPaso>[
    ProgresoPaso(icon: Icons.hardware, titulo: 'Anclaje'),
    ProgresoPaso(icon: Icons.view_in_ar, titulo: 'Aluminio'),
    ProgresoPaso(icon: Icons.window, titulo: 'Vidrio'),
    ProgresoPaso(icon: Icons.water_drop, titulo: 'Sellos'),
    ProgresoPaso(icon: Icons.task_alt, titulo: 'Finalizado'),
  ];

  Future<void> _confirmarRegistro(
    BuildContext context, {
    required int stepIndex,
    required String stepTitle,
  }) async {
    // Fix: confirma antes de marcar el paso; cancela no cambia el progreso.
    final confirmed = await AppAlertDialog.showConfirmacion(
      context: context,
      titulo: '¿Registrar $stepTitle?',
      mensaje: '¿Desea registrar este paso de la instalación?',
      cancelarTexto: 'Cancelar',
      confirmarTexto: 'Registrar',
      iconAsset: 'assets/icons/alerta.svg',
    );
    if (!context.mounted || confirmed != true) return;
    controller.registrarPaso(stepIndex);
  }

  // Fix: revertir un paso registrado (aún sin "Guardar instalación").
  Future<void> _confirmarRevertir(
    BuildContext context, {
    required int stepIndex,
    required String stepTitle,
  }) async {
    final confirmed = await AppAlertDialog.showConfirmacion(
      context: context,
      titulo: '¿Revertir $stepTitle?',
      mensaje: 'El paso quedará pendiente nuevamente.',
      cancelarTexto: 'Cancelar',
      confirmarTexto: 'Revertir',
      iconAsset: 'assets/icons/alerta.svg',
    );
    if (!context.mounted || confirmed != true) return;
    controller.revertirPaso(stepIndex);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(left: 28, right: 28, bottom: 16, top: 16),
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.08),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          for (var i = 0; i < _pasos.length; i++)
            InstalarProgresoPasoTilePage(
              paso: _pasos[i],
              showConnector: i < _pasos.length - 1,
              enabled: controller.puedeRegistrarPaso(i),
              completed: controller.pasoCompletado(i),
              fechaRegistro: controller.fechaRegistroPaso(i),
              onRegistrar: () => _confirmarRegistro(
                context,
                stepIndex: i,
                stepTitle: _pasos[i].titulo,
              ),
              canRevert: controller.puedeRevertirPaso(i),
              onRevertir: () => _confirmarRevertir(
                context,
                stepIndex: i,
                stepTitle: _pasos[i].titulo,
              ),
            ),
        ],
      ),
    );
  }
}
