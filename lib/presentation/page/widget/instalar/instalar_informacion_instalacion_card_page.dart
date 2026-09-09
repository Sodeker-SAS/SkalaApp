import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/core/build_context_extension.dart';
import 'package:skala/domian/entities/listado_estructuras.dart';
import 'package:skala/presentation/controller/instalar_controller.dart';
import 'package:skala/presentation/page/widget/instalar/instalar_estructura_especificaciones_panel.dart';
import 'package:skala/presentation/page/widget/instalar/intalar_progresos_btn_page.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/utils/porcentaje_format_utils.dart';
import 'package:skala/presentation/widgets/app_alert_dialog.dart';

class InstalarInformacionInstalacionCardPage extends StatelessWidget {
  const InstalarInformacionInstalacionCardPage({
    super.key,
    required this.estructura,
    required this.controller,
  });
  final ListadoEstructuras estructura;
  final InstalarController controller;

  // Fix: tras confirmar, persiste vía GuardarInstalacionUseCase; muestra error si falla.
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
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error)));
      }
      return;
    }
    // Fix: /instalar ahora también se abre desde un artículo dentro de una
    // remisión expandida (no solo desde /listado_estructura); go() fijo a esa
    // ruta rompía porque exige Obra por extra. pop() vuelve a quien empujó.
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final porcentaje = controller.porcentaje;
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
                    child: Container(
                      decoration: BoxDecoration(
                        color: colorBadgePorcentaje(
                          controller.porcentaje,
                        ).withValues(alpha: 0.2),
                        borderRadius: AppBorderRadius.circular,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.only(
                          top: 10,
                          bottom: 10,
                          left: 20,
                          right: 20,
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.flag,
                                      color: colorBadgePorcentaje(
                                        controller.porcentaje,
                                      ),
                                      size: 30,
                                    ),
                                    SizedBox(width: 10),
                                    Text(
                                      'Progreso de la instalación',
                                      style: TextStyle(
                                        fontSize: 14 * context.fontScale,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            _buildPorcentajeBar(controller.porcentaje),
                            const SizedBox(height: 5),
                            mostrarRecordatorioInstalacion(porcentaje)
                                ? Padding(
                                    padding: const EdgeInsets.only(top: 5),
                                    child: SizedBox(
                                      width: double.infinity,
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        children: [
                                          Icon(
                                            iconoAdvertenciaInstalacion(
                                                  porcentaje,
                                                )
                                                ? Icons.warning
                                                : Icons.info,
                                            color: colorBadgePorcentaje(
                                              porcentaje,
                                            ),
                                            size: 30,
                                          ),
                                          SizedBox(width: 10),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  'Recuerda',
                                                  style: TextStyle(
                                                    fontSize:
                                                        14 * context.fontScale,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                                Text(
                                                  'Guarda el progreso con frecuencia para mantener tu instalación al actualizada.',
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                : Padding(
                                    padding: const EdgeInsets.only(top: 5),
                                    child: SizedBox(
                                      width: double.infinity,
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        children: [
                                          Icon(
                                            Icons.check_circle,
                                            color: AppColors.success,
                                            size: 30,
                                          ),
                                          SizedBox(width: 10),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Text(
                                                  'Instalación completada',
                                                  style: TextStyle(
                                                    fontSize:
                                                        14 * context.fontScale,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                                SizedBox(height: 3),
                                                Text(
                                                  'La instalación ha calcanzado el 100%.',
                                                  style: TextStyle(
                                                    fontSize:
                                                        12 * context.fontScale,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                          ],
                        ),
                      ),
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
                          shape: RoundedRectangleBorder(
                            borderRadius: AppBorderRadius.circular,
                          ),
                        ),
                        onPressed: busy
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

const double _anchuraBarra = 20;
Widget _buildPorcentajeBar(double porcentaje) {
  final value = porcentaje.clamp(0.0, 1.0);

  return LayoutBuilder(
    builder: (context, constraints) {
      return Stack(
        children: [
          Container(
            height: _anchuraBarra,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(5),
            ),
          ),
          Container(
            height: _anchuraBarra,
            width: constraints.maxWidth * value,
            decoration: BoxDecoration(
              color: colorBadgePorcentaje(porcentaje),
              borderRadius: BorderRadius.circular(5),
            ),
          ),
        ],
      );
    },
  );
}
