import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/domain/entities/listado_estructuras.dart';
import 'package:skala/domain/entities/pieza_obra.dart';
import 'package:skala/domain/services/porcentaje_instalacion_reglas.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/utils/build_context_extension.dart';
import 'package:skala/presentation/widgets/porcentaje_avance_ring.dart';

// Fix: tarjeta de pieza del tab Instalar (OP, pieza X de Y, ubicación,
// remisiones y % de instalación); sin color por ahora.
class PiezaObraCard extends StatelessWidget {
  const PiezaObraCard({super.key, required this.piece, this.onAfterInstall});

  final PiezaObra piece;
  // Fix: al volver de /instalar se recarga la lista (anillo con el % nuevo).
  final Future<void> Function()? onAfterInstall;

  // Fix: tocar la pieza abre /instalar con la OP (igual que la lista anterior
  // y el escáner); /piezas no trae alto/ancho/vidrio, el panel queda sin specs.
  Future<void> _openInstallation(BuildContext context) async {
    final description = piece.description.trim();
    await context.push(
      '/instalar',
      extra: ListadoEstructuras(
        referencia: piece.productionOrder,
        ubicacion: description.isEmpty ? null : description,
        // Fix: API 0–100; /instalar espera fracción 0–1.
        porcentajeInstalacion: PorcentajeInstalacionReglas.desdeEscalaApi(
          piece.installationPercentage,
        ),
        // Fix: pieza n/total en el encabezado de /instalar.
        piece: piece.piece,
        totalPieces: piece.totalPieces,
        // Fix: pasos ya subidos (proceso_instalacion) para /instalar.
        installationSteps: piece.installationSteps,
        installationStatus: piece.installationStatus,
      ),
    );
    if (!context.mounted) return;
    await onAfterInstall?.call();
  }

  @override
  Widget build(BuildContext context) {
    final fontScale = context.fontScale;
    final captionStyle = TextStyle(
      fontSize: 12 * fontScale,
      color: AppColors.textGrey,
    );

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
              Container(width: 4, color: AppColors.primary),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'OP: ${piece.productionOrder}',
                              style: TextStyle(
                                fontSize: 14 * fontScale,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textBlack,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              // Fix: mismo formato que el tab Detalles (1/3).
                              'Pieza: ${piece.piece}/${piece.totalPieces}',
                              style: captionStyle,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              piece.description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13 * fontScale,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textBlack,
                              ),
                            ),
                            if (piece.remissions.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(
                                    Icons.description_outlined,
                                    size: 14,
                                    color: AppColors.textGrey,
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      'Remisión ${piece.remissions.join(', ')}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: captionStyle,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Fix: API en 0-100; el anillo espera fracción 0-1.
                      PorcentajeAvanceRing(
                        porcentaje: PorcentajeInstalacionReglas.desdeEscalaApi(
                          piece.installationPercentage,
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
