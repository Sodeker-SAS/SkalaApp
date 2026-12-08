import 'package:material_ui/material_ui.dart';
import 'package:skala/domain/entities/architectural_reference.dart';
import 'package:skala/presentation/page/widget/instalacion_referencia/estado_tab_button.dart'
    show unidades;
import 'package:skala/presentation/page/widget/instalacion_referencia/instalacion_referencia_colores.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/utils/build_context_extension.dart';

/// Tarjeta de una referencia: código, serie y ubicación, barra de avance y
/// conteos (por instalar, en proceso, instaladas, sin recibir).
class ReferenciaCard extends StatelessWidget {
  const ReferenciaCard({
    super.key,
    required this.reference,
    required this.onTap,
  });

  final ArchitecturalReference reference;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final r = reference;
    final f = context.fontScale;
    final missing = (r.total - r.received).clamp(0, r.total);
    // Como en el mockup: título = sistema (serie) y debajo la ubicación.
    final title = r.isUnreferenced
        ? 'Sin referencia'
        : (r.series ?? unidades(r.total));
    final subtitle = r.isUnreferenced
        ? 'OP sin ítem de contrato · se corrige en la web'
        : r.location;
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: InstalacionReferenciaColores.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    constraints: const BoxConstraints(minWidth: 58),
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: InstalacionReferenciaColores.codeBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      r.isUnreferenced ? 'Sin ref.' : r.displayName,
                      style: TextStyle(
                        fontSize: (r.isUnreferenced ? 14 : 18) * f,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15 * f,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        if (subtitle != null)
                          Text(
                            subtitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13 * f,
                              color: InstalacionReferenciaColores.muted,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: InstalacionReferenciaColores.muted,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              AvanceBarra(
                total: r.total,
                done: r.installed,
                inProgress: r.inProgress,
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 14,
                runSpacing: 6,
                children: [
                  _count(
                    f,
                    r.pendingInstall,
                    'por instalar',
                    InstalacionReferenciaColores.pending,
                  ),
                  _count(
                    f,
                    r.inProgress,
                    'en proceso',
                    InstalacionReferenciaColores.inProgress,
                  ),
                  _count(
                    f,
                    r.installed,
                    'de ${r.total} instaladas',
                    InstalacionReferenciaColores.installed,
                  ),
                  if (missing > 0)
                    Text(
                      '$missing sin recibir',
                      style: TextStyle(
                        fontSize: 13 * f,
                        color: InstalacionReferenciaColores.warningFg,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _count(double f, int n, String label, Color color) => Text.rich(
    TextSpan(
      children: [
        TextSpan(
          text: '$n',
          style: TextStyle(fontWeight: FontWeight.w700, color: color),
        ),
        TextSpan(text: ' $label'),
      ],
    ),
    style: TextStyle(
      fontSize: 13 * f,
      color: InstalacionReferenciaColores.body,
    ),
  );
}

/// Barra de avance: instaladas (verde) y en proceso (azul) sobre el total.
class AvanceBarra extends StatelessWidget {
  const AvanceBarra({
    super.key,
    required this.total,
    required this.done,
    required this.inProgress,
  });

  final int total;
  final int done;
  final int inProgress;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: SizedBox(
        height: 8,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            double part(int n) =>
                total <= 0 ? 0 : width * (n.clamp(0, total) / total);
            return ColoredBox(
              color: InstalacionReferenciaColores.track,
              child: Row(
                children: [
                  SizedBox(
                    width: part(done),
                    height: 8,
                    child: const ColoredBox(
                      color: InstalacionReferenciaColores.done,
                    ),
                  ),
                  SizedBox(
                    width: part(
                      inProgress,
                    ).clamp(0, width - part(done)).toDouble(),
                    height: 8,
                    child: const ColoredBox(
                      color: InstalacionReferenciaColores.doneLight,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
