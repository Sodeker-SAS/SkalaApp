import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/presentation/utils/build_context_extension.dart';
import 'package:skala/domain/entities/listado_estructuras.dart';
import 'package:skala/presentation/controller/instalar_controller.dart';
import 'package:skala/presentation/page/widget/instalar/instalar_estructura_especificaciones_panel.dart';
import 'package:skala/presentation/page/widget/instalar/instalar_informacion_card.dart';
import 'package:skala/presentation/page/widget/instalar/intalar_progresos_btn_page.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/widgets/app_alert_dialog.dart';
import 'package:skala/presentation/widgets/send_error_alert.dart';

class InstalarInformacionInstalacionCardPage extends StatelessWidget {
  const InstalarInformacionInstalacionCardPage({
    super.key,
    required this.estructura,
    required this.controller,
  });
  final ListadoEstructuras estructura;
  final InstalarController controller;

  Future<void> _confirmarGuardado(BuildContext context) async {
    final confirmado = await AppAlertDialog.showConfirmacion(
      context: context,
      titulo: '¿Guardar instalación?',
      mensaje: '¿Desea guardar la instalación?',
      cancelarTexto: 'Cancelar',
      confirmarTexto: 'Guardar',
      iconAsset: 'assets/icons/alerta.svg',
    );
    if (!context.mounted || confirmado != true) return;

    final ok = await controller.guardarInstalacion();
    if (!context.mounted) return;
    if (!ok) {
      final error = controller.errorMessage;
      if (error != null) {
        // Fix: alerta (no SnackBar) para que se vea qué campo pidió el backend.
        await SendErrorAlert.show(context, message: error);
      }
      return;
    }
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final busy = controller.busy || controller.cargandoInicial;

        return Center(
          child: Card(
            color: AppColors.background,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                InstalarEstructuraEspecificacionesPanel(estructura: estructura),
                IntalarProgresosBtnPage(controller: controller),
                const SizedBox(height: 10),
                if (controller.cargandoInicial)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: CircularProgressIndicator(),
                  )
                else ...[
                  Padding(
                    padding: const EdgeInsets.only(
                      top: 10,
                      left: 20,
                      right: 20,
                      bottom: 20,
                    ),
                    child: InstalarInformacionCard(
                      controller: controller,
                      estructura: estructura,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 20, right: 20),
                    child: SizedBox(
                      width: double.infinity,
                      height: 60,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: AppColors.textWhite,
                          // Fix: instalación cerrada (estado 2, o 1 + 100 % viejo) → GUARDAR en gris.
                          disabledBackgroundColor: AppColors.lockedFieldBorder,
                          disabledForegroundColor: AppColors.textWhite,
                          shape: RoundedRectangleBorder(
                            borderRadius: AppBorderRadius.circular,
                          ),
                        ),
                        onPressed: busy || controller.instalacionCerrada
                            ? null
                            : () => _confirmarGuardado(context),
                        child: busy
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                'GUARDAR',
                                style: TextStyle(
                                  fontSize: 16 * context.fontScale,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }
}
