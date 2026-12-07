import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/domain/entities/especificacion_remision.dart';
import 'package:skala/domain/services/porcentaje_instalacion_reglas.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/utils/build_context_extension.dart';
import 'package:skala/presentation/utils/especificacion_instalacion_route.dart';
import 'package:skala/presentation/widgets/especificacion_lineas.dart';
import 'package:skala/presentation/widgets/porcentaje_avance_ring.dart';

// Fix: card fija al inicio del tab Instalar con la especificación y su %;
// al tocarla abre /instalar.
class EspecificacionInstalarCard extends StatelessWidget {
  const EspecificacionInstalarCard({
    super.key,
    required this.specification,
    this.onAfterInstall,
  });

  final EspecificacionRemision specification;
  // Fix: al volver de /instalar se recarga la lista.
  final Future<void> Function()? onAfterInstall;

  Future<void> _openInstallation(BuildContext context) async {
    await context.push(
      '/instalar',
      extra: especificacionToInstalacion(specification),
    );
    if (!context.mounted) return;
    await onAfterInstall?.call();
  }

  @override
  Widget build(BuildContext context) {
    final fontScale = context.fontScale;

    return Material(
      elevation: 2,
      shadowColor: Colors.black.withValues(alpha: 0.08),
      borderRadius: AppBorderRadius.circular,
      clipBehavior: Clip.antiAlias,
      color: Colors.white,
      child: InkWell(
        onTap: () => _openInstallation(context),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 4, color: AppColors.secondary),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              // Fix: la referencia hace de título de la card.
                              'Referencia: ${specification.reference}',
                              style: TextStyle(
                                fontSize: 14 * fontScale,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textBlack,
                              ),
                            ),
                            const SizedBox(height: 4),
                            EspecificacionLineas(
                              specification: specification,
                              style: TextStyle(
                                fontSize: 12 * fontScale,
                                color: AppColors.textGrey,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      PorcentajeAvanceRing(
                        porcentaje: PorcentajeInstalacionReglas.desdeEscalaApi(
                          specification.installationPercentage,
                        ),
                        size: 52,
                        strokeWidth: 5,
                        fontSize: 12,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
