import 'package:material_ui/material_ui.dart';
import 'package:skala/presentation/utils/build_context_extension.dart';
import 'package:skala/domain/entities/listado_estructuras.dart';
import 'package:skala/presentation/controller/instalar_controller.dart';
import 'package:skala/presentation/theme/app_border_radius.dart'
    show AppBorderRadius;
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/utils/porcentaje_format_utils.dart';

class InstalarInformacionCard extends StatelessWidget {
  const InstalarInformacionCard({
    super.key,
    required this.estructura,
    required this.controller,
  });

  final ListadoEstructuras estructura;
  final InstalarController controller;

  @override
  Widget build(BuildContext context) {
    final porcentaje = controller.porcentaje;
    return Container(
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
                      color: colorBadgePorcentaje(controller.porcentaje),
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
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Icon(
                            iconoAdvertenciaInstalacion(porcentaje)
                                ? Icons.warning
                                : Icons.info,
                            color: colorBadgePorcentaje(porcentaje),
                            size: 30,
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Recuerda',
                                  style: TextStyle(
                                    fontSize: 14 * context.fontScale,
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
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.check_circle,
                            color: AppColors.success,
                            size: 30,
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Instalación completada',
                                  style: TextStyle(
                                    fontSize: 14 * context.fontScale,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(height: 3),
                                Text(
                                  'La instalación ha calcanzado el 100%.',
                                  style: TextStyle(
                                    fontSize: 12 * context.fontScale,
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
