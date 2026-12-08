import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skala/application/instalacion_referencia/cargar_referencias_obra.dart';
import 'package:skala/domain/entities/architectural_reference.dart';
import 'package:skala/presentation/controller/referencias_obra_controller.dart';
import 'package:skala/presentation/page/widget/instalacion_referencia/instalacion_referencia_colores.dart';
import 'package:skala/presentation/page/widget/instalacion_referencia/referencia_card.dart';
import 'package:skala/presentation/page/widget/instalacion_referencia/unidades_referencia_route_args.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/utils/build_context_extension.dart';

/// Pestaña Instalar: referencias de la obra con filtros rápidos por estado.
/// Tocar una abre sus unidades.
class ReferenciasObraListado extends StatelessWidget {
  const ReferenciasObraListado({
    super.key,
    required this.controller,
    this.header,
  });

  final ReferenciasObraController controller;
  // Contenido fijo arriba (p. ej. la especificación de la obra).
  final Widget? header;

  static const _filters = [
    (
      FiltroReferencias.porInstalar,
      'Por instalar',
      InstalacionReferenciaColores.pending,
    ),
    (
      FiltroReferencias.enProceso,
      'En proceso',
      InstalacionReferenciaColores.inProgress,
    ),
    (
      FiltroReferencias.instaladas,
      'Instaladas',
      InstalacionReferenciaColores.installed,
    ),
  ];

  Future<void> _open(BuildContext context, ArchitecturalReference r) async {
    final obraCode = controller.obraCode;
    if (obraCode == null) return;
    await context.push(
      UnidadesReferenciaRouteArgs.path,
      extra: UnidadesReferenciaRouteArgs(
        obraCode: obraCode,
        contractItemId: r.contractItemId,
        title: r.displayName,
        subtitle: r.series ?? r.location,
      ),
    );
    await controller.reload();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final references = controller.references;
        if (references == null) {
          if (controller.busy) {
            return const Center(child: CircularProgressIndicator());
          }
          return _Message(
            text:
                controller.errorMessage ??
                'No se pudieron cargar las referencias',
            onRetry: controller.reload,
          );
        }
        final visible = controller.visibleReferences;
        final counts = controller.counts;
        final f = context.fontScale;
        return Column(
          children: [
            ?header,
            Expanded(
              child: RefreshIndicator(
                onRefresh: controller.reload,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: EdgeInsets.fromLTRB(
                    10,
                    0,
                    10,
                    16 + MediaQuery.paddingOf(context).bottom,
                  ),
                  children: [
                    Row(
                      children: [
                        for (final (filter, label, color) in _filters) ...[
                          Expanded(
                            child: _FilterChipCard(
                              count: counts[filter] ?? 0,
                              label: label,
                              color: color,
                              active: controller.filter == filter,
                              onTap: () => controller.toggleFilter(filter),
                            ),
                          ),
                          if (filter != _filters.last.$1)
                            const SizedBox(width: 8),
                        ],
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      controller.filter == FiltroReferencias.todas
                          ? 'Toca un estado para ver solo las referencias que lo tienen.'
                          : 'Filtrando por estado. Toca de nuevo para ver todas.',
                      style: TextStyle(
                        fontSize: 12 * f,
                        color: InstalacionReferenciaColores.muted,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (visible.isEmpty)
                      _Message(
                        text: references.isEmpty
                            ? 'Esta obra no tiene órdenes de producción.'
                            : 'No hay referencias con ese filtro.',
                      )
                    else
                      for (final r in visible) ...[
                        ReferenciaCard(
                          reference: r,
                          onTap: () => _open(context, r),
                        ),
                        const SizedBox(height: 10),
                      ],
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _FilterChipCard extends StatelessWidget {
  const _FilterChipCard({
    required this.count,
    required this.label,
    required this.color,
    required this.active,
    required this.onTap,
  });

  final int count;
  final String label;
  final Color color;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final f = context.fontScale;
    return Semantics(
      button: true,
      selected: active,
      child: Material(
        color: active ? InstalacionReferenciaColores.selectedBg : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: active
                ? AppColors.primary
                : InstalacionReferenciaColores.border,
            width: active ? 2 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 22 * f,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12 * f,
                    color: InstalacionReferenciaColores.body,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text, this.onRetry});

  final String text;
  final Future<void> Function()? onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14 * context.fontScale,
              color: AppColors.textGrey,
            ),
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 12),
            TextButton(onPressed: onRetry, child: const Text('Reintentar')),
          ],
        ],
      ),
    );
  }
}
