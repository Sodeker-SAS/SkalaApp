import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skala/application/instalacion_referencia/cargar_referencias_obra.dart';
import 'package:skala/domain/entities/architectural_reference.dart';
import 'package:skala/presentation/controller/referencias_obra_controller.dart';
import 'package:skala/presentation/page/widget/instalacion_referencia/filtro_estado_card.dart';
import 'package:skala/presentation/page/widget/instalacion_referencia/instalacion_referencia_colores.dart';
import 'package:skala/presentation/page/widget/instalacion_referencia/referencia_card.dart';
import 'package:skala/presentation/page/widget/instalacion_referencia/unidades_referencia_route_args.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/utils/accion_escaneo.dart';
import 'package:skala/presentation/utils/build_context_extension.dart';

/// Pestaña Instalar: referencias de la obra con filtros rápidos por estado.
/// Tocar una abre sus unidades; «Escanear QR» va a la unidad de la pieza.
class ReferenciasObraListado extends StatelessWidget {
  const ReferenciasObraListado({super.key, required this.controller});

  final ReferenciasObraController controller;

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
        notReceived: (r.total - r.received).clamp(0, r.total),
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
        return Stack(
          children: [
            RefreshIndicator(
              onRefresh: controller.reload,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                // Abajo deja sitio al botón «Escanear QR».
                padding: EdgeInsets.fromLTRB(
                  14,
                  2,
                  14,
                  96 + MediaQuery.paddingOf(context).bottom,
                ),
                children: [
                  Row(
                    children: [
                      for (final (filter, label, color) in _filters) ...[
                        Expanded(
                          child: FiltroEstadoCard(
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
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Text(
                      controller.filter == FiltroReferencias.todas
                          ? 'Toca un estado para ver solo las referencias que lo tienen.'
                          : 'Filtrando por estado. Toca de nuevo para ver todas.',
                      style: TextStyle(
                        fontSize: 12 * f,
                        color: InstalacionReferenciaColores.muted,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Text(
                      'REFERENCIAS ARQUITECTÓNICAS',
                      style: TextStyle(
                        fontSize: 13 * f,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.5,
                        color: InstalacionReferenciaColores.muted,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (visible.isEmpty)
                    _Message(
                      text: references.isEmpty
                          ? 'Esta obra no tiene órdenes de producción.'
                          : controller.hasActiveSearch
                          ? 'No hay referencias con ese texto.'
                          : 'No hay referencias con ese filtro.',
                    )
                  else
                    for (final r in visible) ...[
                      ReferenciaCard(
                        reference: r,
                        onTap: () => _open(context, r),
                      ),
                      const SizedBox(height: 12),
                    ],
                ],
              ),
            ),
            Positioned(
              right: 16,
              bottom: 20 + MediaQuery.paddingOf(context).bottom,
              child: _ScanButton(
                onPressed: () =>
                    context.push('/scaner', extra: AccionEscaneo.instalar),
              ),
            ),
          ],
        );
      },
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

/// Botón flotante «Escanear QR» (mockup): abre el escáner en modo Instalar.
class _ScanButton extends StatelessWidget {
  const _ScanButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: FilledButton.icon(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 4,
          shadowColor: const Color(0x4D28325A),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          shape: const StadiumBorder(),
          textStyle: TextStyle(
            fontSize: 15 * context.fontScale,
            fontWeight: FontWeight.w500,
          ),
        ),
        icon: const Icon(Icons.qr_code_scanner_rounded, size: 20),
        label: const Text('Escanear QR'),
      ),
    );
  }
}
