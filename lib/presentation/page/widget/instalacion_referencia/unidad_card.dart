import 'package:material_ui/material_ui.dart';
import 'package:skala/domain/entities/installable_unit.dart';
import 'package:skala/domain/services/pasos_instalacion_reglas.dart';
import 'package:skala/presentation/page/widget/instalacion_referencia/instalacion_referencia_colores.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/utils/build_context_extension.dart';

/// Fila de una unidad: casilla de selección (si se puede instalar),
/// ubicación en obra, estado, OP/pieza y los 5 pasos.
class UnidadCard extends StatelessWidget {
  const UnidadCard({
    super.key,
    required this.unit,
    required this.selected,
    required this.onToggle,
    required this.onOpen,
  });

  final InstallableUnit unit;
  final bool selected;
  final VoidCallback onToggle;
  final VoidCallback onOpen;

  static const _stepNames = [
    'Anclaje',
    'Aluminio',
    'Vidrio',
    'Sellos',
    'Finalizado',
  ];

  @override
  Widget build(BuildContext context) {
    final f = context.fontScale;
    final u = unit;
    final (badge, badgeBg, badgeFg) = u.isInstalled
        ? (
            'Instalada',
            InstalacionReferenciaColores.installedBg,
            InstalacionReferenciaColores.installedFg,
          )
        : u.isInProgress
        ? (
            'En proceso',
            InstalacionReferenciaColores.inProgressBg,
            InstalacionReferenciaColores.inProgressFg,
          )
        : (
            'Por instalar',
            InstalacionReferenciaColores.pendingBg,
            InstalacionReferenciaColores.pendingFg,
          );
    final title = u.siteLocation ?? 'OP ${u.productionOrder}';
    final steps = PasosInstalacionReglas.indicesDesdeCodigos(
      u.installationSteps,
    );
    return Container(
      decoration: BoxDecoration(
        color: selected
            ? InstalacionReferenciaColores.selectedBg
            : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: selected
              ? AppColors.primary
              : InstalacionReferenciaColores.border,
        ),
      ),
      child: Row(
        children: [
          if (u.canInstall)
            SizedBox(
              width: 52,
              child: Checkbox(
                value: selected,
                onChanged: (_) => onToggle(),
                activeColor: AppColors.primary,
                semanticLabel: 'Seleccionar $title',
              ),
            ),
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: onOpen,
              child: Padding(
                padding: EdgeInsets.fromLTRB(u.canInstall ? 0 : 14, 12, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: TextStyle(
                              fontSize: 15 * f,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: badgeBg,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            badge,
                            style: TextStyle(
                              fontSize: 12 * f,
                              fontWeight: FontWeight.w500,
                              color: badgeFg,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'OP ${u.productionOrder} · Pieza ${u.piece}/${u.totalPieces}',
                      style: TextStyle(
                        fontSize: 13 * f,
                        color: InstalacionReferenciaColores.muted,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        for (var i = 0; i < _stepNames.length; i++) ...[
                          Tooltip(
                            message: _stepNames[i],
                            child: Container(
                              width: 26,
                              height: 6,
                              decoration: BoxDecoration(
                                color: steps.contains(i)
                                    ? InstalacionReferenciaColores.done
                                    : const Color(0xFFDDE0E8),
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                        ],
                        const SizedBox(width: 2),
                        Text(
                          '${u.percentageInt} %',
                          style: TextStyle(
                            fontSize: 12 * f,
                            color: InstalacionReferenciaColores.muted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
